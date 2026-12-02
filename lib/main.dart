import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'core/api/api_client.dart';
import 'core/api/api_exception.dart';
import 'core/auth/auth_provider.dart';
import 'core/config/app_config.dart';
import 'core/localization/app_text.dart';
import 'core/localization/app_language_provider.dart';
import 'core/offline/offline_db.dart';
import 'core/offline/offline_identity.dart';
import 'core/offline/sync_manager.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/inbound/inbound_repository.dart';
import 'features/outbound/outbound_repository.dart';
import 'features/stock_opname/stock_opname_repository.dart';
import 'features/stock_transfer/transfer_transaction_repository.dart';
import 'shared/utils/connectivity_checker.dart';
import 'shared/widgets/omni_snackbar.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment config (.env)
  await AppConfig.init();

  // Init offline storage
  await OfflineDb.init();

  runApp(const ProviderScope(child: OmniWarehouseApp()));
}

class OmniWarehouseApp extends ConsumerStatefulWidget {
  const OmniWarehouseApp({super.key});

  @override
  ConsumerState<OmniWarehouseApp> createState() => _OmniWarehouseAppState();
}

class _OmniWarehouseAppState extends ConsumerState<OmniWarehouseApp> {
  StreamSubscription<bool>? _connectivitySubscription;
  Timer? _syncRetryTimer;
  bool? _wasOnline;
  bool _isAutoSyncing = false;
  bool _isAutoPreloading = false;
  final Set<String> _preloadedFeatures = {};

  @override
  void initState() {
    super.initState();
    _connectivitySubscription =
        ConnectivityChecker.instance.onlineChanges.listen(_handleConnectivity);
    ConnectivityChecker.instance.isOnline().then(_handleConnectivity);
    _syncRetryTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      ConnectivityChecker.instance.isOnline().then((online) {
        _handleConnectivity(online);
        if (online) {
          _syncOfflineQueues();
          _preloadOfflineData();
        }
      });
    });
    // Initialize auth state dari secure storage saat app start
    Future.microtask(() {
      ref.read(authProvider.notifier).initialize();
    });
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    _syncRetryTimer?.cancel();
    super.dispose();
  }

  void _handleConnectivity(bool online) {
    final wasOnline = _wasOnline;
    _wasOnline = online;
    ref.read(connectivityStatusProvider.notifier).state = online;
    if (online && wasOnline != true) {
      _syncOfflineQueues();
      _preloadOfflineData();
    }
  }

  Future<void> _preloadOfflineData() async {
    if (_isAutoPreloading) return;
    _isAutoPreloading = true;
    try {
      if (!await ConnectivityChecker.instance.isOnline()) return;
      final auth = ref.read(authProvider);
      if (!auth.isAuthenticated || auth.tenantSlug == null) return;

      final tenantSlug = auth.tenantSlug!;
      final ownerKey = offlineOwnerKey(userId: auth.userId, token: auth.token!);
      final preloadKey = '$tenantSlug:$ownerKey';
      await _preloadFeature(
        '$preloadKey:inbound-options',
        'inbound master data',
        () => ref.read(inboundRepositoryProvider.notifier).cacheMasterOptions(),
      );
      await _preloadFeature('$preloadKey:inbound-history', 'inbound', () async {
        final repository = ref.read(inboundDataSourceProvider);
        var page = 1;
        while (true) {
          final result = await repository.getManifests(
            tenantSlug,
            filters: page == 1 ? const {} : {'page': page},
          );
          if (result.manifests.isEmpty ||
              result.currentPage != page ||
              page >= result.lastPage) {
            break;
          }
          page++;
        }
      });
      if (!await ConnectivityChecker.instance.isOnline()) return;

      await _preloadFeature(
        '$preloadKey:outbound-options',
        'outbound master data',
        () => ref.read(outboundRepositoryProvider.notifier).loadMasterOptions(),
      );
      await _preloadFeature(
        '$preloadKey:outbound-history',
        'outbound',
        () async {
          final repository = ref.read(outboundDataSourceProvider);
          var page = 1;
          var allDetailsCached = true;
          while (true) {
            final result = await repository.getManifests(
              tenantSlug,
              filters: page == 1 ? const {} : {'page': page},
            );
            allDetailsCached = allDetailsCached && result.detailsCached;
            if (result.manifests.isEmpty ||
                result.currentPage != page ||
                page >= result.lastPage) {
              break;
            }
            page++;
          }
          if (!allDetailsCached) {
            throw const NetworkException(
              'Sebagian detail outbound belum berhasil disimpan offline.',
            );
          }
        },
      );
      if (!await ConnectivityChecker.instance.isOnline()) return;

      await _preloadFeature(
        '$preloadKey:opname',
        'stock opname',
        () async {
          final repository = ref.read(stockOpnameDataSourceProvider);
          var page = 1;
          while (true) {
            final result = await repository.getSessions(tenantSlug, page: page);
            if (result.sessions.isEmpty ||
                result.currentPage != page ||
                page >= result.lastPage) {
              break;
            }
            page++;
          }
        },
      );
      if (!await ConnectivityChecker.instance.isOnline()) return;

      await _preloadFeature(
        '$preloadKey:transfer-options',
        'stock transfer master data',
        () async {
          await ref.read(transferTransactionRepositoryProvider).getOptions(
                tenantSlug,
              );
        },
      );
      await _preloadFeature(
        '$preloadKey:transfer-history',
        'stock transfer',
        () async {
          final repository = ref.read(transferTransactionRepositoryProvider);
          var page = 1;
          while (true) {
            final result = await repository.getTransactions(
              tenantSlug,
              filters: page == 1 ? const {} : {'page': page},
            );
            if (result.transactions.isEmpty ||
                result.currentPage != page ||
                page >= result.lastPage) {
              break;
            }
            page++;
          }
        },
      );
    } finally {
      _isAutoPreloading = false;
    }
  }

  Future<void> _preloadFeature(
    String key,
    String feature,
    Future<void> Function() preload,
  ) async {
    if (_preloadedFeatures.contains(key)) return;
    try {
      await preload();
      _preloadedFeatures.add(key);
    } on AppException catch (error) {
      debugPrint('Gagal preload data offline $feature: $error');
    } on Exception catch (error) {
      debugPrint('Gagal preload data offline $feature: $error');
    }
  }

  Future<void> _syncOfflineQueues() async {
    if (_isAutoSyncing) return;
    _isAutoSyncing = true;
    try {
      if (!await SyncManager.instance.shouldSyncAutomatically()) return;
      final auth = ref.read(authProvider);
      if (!auth.isAuthenticated || auth.tenantSlug == null) return;

      final tenantSlug = auth.tenantSlug!;
      final ownerKey = offlineOwnerKey(userId: auth.userId, token: auth.token!);
      final result = await SyncManager.instance.syncAllQueues(
        dio: ref.read(dioProvider),
        tenantSlug: tenantSlug,
        ownerKey: ownerKey,
        authToken: auth.token!,
      );
      if (result.inboundSyncedCount > 0) {
        await ref.read(inboundRepositoryProvider.notifier).loadManifests();
      }
      if (result.outboundSyncedCount > 0) {
        await ref.read(outboundRepositoryProvider.notifier).loadManifests();
      }
      if (result.opnameSyncedCount > 0) {
        await ref
            .read(stockOpnameRepositoryProvider.notifier)
            .loadActiveSession();
      }
      if (mounted &&
          !ref.read(connectivityStatusProvider) &&
          result.failureCount > 0) {
        OmniSnackbar.show(
          context,
          message:
              '${result.syncedCount} transaksi tersinkron; ${result.failureCount} perlu dicoba ulang.',
          icon: Icons.error_outline_rounded,
        );
      }
    } on DioException catch (error) {
      if (mounted && !ref.read(connectivityStatusProvider)) {
        OmniSnackbar.show(
          context,
          message: error.message ?? 'Sinkronisasi otomatis gagal.',
          icon: Icons.error_outline_rounded,
        );
      }
    } catch (error) {
      if (mounted && !ref.read(connectivityStatusProvider)) {
        OmniSnackbar.show(
          context,
          message: 'Sinkronisasi otomatis gagal: $error',
          icon: Icons.error_outline_rounded,
        );
      }
    } finally {
      _isAutoSyncing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(appLanguageProvider);
    ref.listen(authProvider, (previous, next) {
      if (next.isAuthenticated && previous?.isAuthenticated != true) {
        ConnectivityChecker.instance.isOnline().then((online) {
          if (online) {
            _syncOfflineQueues();
            _preloadOfflineData();
          }
        });
      }
    });
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'OmniWarehouse',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      locale: locale,
      supportedLocales: const [Locale('id'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => AppLanguageScope(
        languageCode: locale.languageCode,
        child: child ?? const SizedBox.shrink(),
      ),
      routerConfig: router,
    );
  }
}

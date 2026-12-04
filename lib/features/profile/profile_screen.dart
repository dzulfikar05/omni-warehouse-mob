import 'package:flutter/material.dart' hide Text;
import '../../core/localization/app_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/api/api_client.dart';
import '../../core/auth/auth_provider.dart';
import '../../core/localization/app_language_provider.dart';
import '../../core/offline/offline_db.dart';
import '../../core/offline/offline_identity.dart';
import '../../core/offline/sync_manager.dart';
import '../../core/theme/app_colors.dart';
import '../inbound/inbound_repository.dart';
import '../outbound/outbound_repository.dart';
import '../stock_opname/stock_opname_repository.dart';
import '../../shared/utils/connectivity_checker.dart';
import '../../shared/widgets/omni_app_bar.dart';
import '../../shared/widgets/omni_snackbar.dart';
import '../../shared/widgets/searchable_dropdown_form_field.dart';
import '../../shared/widgets/omni_status_badge.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _hapticEnabled = true;
  bool _automaticSyncEnabled = true;
  bool _isLoadingSyncSetting = true;
  bool _isSavingSyncSetting = false;

  @override
  void initState() {
    super.initState();
    _loadAutomaticSyncSetting();
  }

  Future<void> _loadAutomaticSyncSetting() async {
    try {
      final enabled = await OfflineDb.isAutomaticSyncEnabled();
      if (mounted) setState(() => _automaticSyncEnabled = enabled);
    } catch (error) {
      if (mounted) {
        OmniSnackbar.show(
          context,
          message: 'Gagal membaca pengaturan sync otomatis: $error',
          icon: Icons.error_outline_rounded,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingSyncSetting = false);
    }
  }

  Future<void> _setAutomaticSyncEnabled(bool enabled) async {
    setState(() => _isSavingSyncSetting = true);
    try {
      await OfflineDb.setAutomaticSyncEnabled(enabled);
      if (!mounted) return;
      setState(() => _automaticSyncEnabled = enabled);
      OmniSnackbar.show(
        context,
        message: enabled
            ? 'Sync otomatis aktif saat internet tersedia.'
            : 'Mode manual aktif. Gunakan tombol Sync untuk mengirim antrean.',
        icon: enabled ? Icons.sync_rounded : Icons.touch_app_rounded,
      );
      if (enabled) await _syncPendingIfOnline();
    } catch (error) {
      if (mounted) {
        OmniSnackbar.show(
          context,
          message: 'Gagal menyimpan pengaturan sync: $error',
          icon: Icons.error_outline_rounded,
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingSyncSetting = false);
    }
  }

  Future<void> _setLanguage(String languageCode) async {
    try {
      await ref.read(appLanguageProvider.notifier).setLanguage(languageCode);
    } catch (error) {
      if (mounted) {
        OmniSnackbar.show(
          context,
          message: 'Gagal menyimpan bahasa: $error',
          icon: Icons.error_outline_rounded,
        );
      }
    }
  }

  Future<void> _syncPendingIfOnline() async {
    if (!await ConnectivityChecker.instance.isOnline()) return;
    final auth = ref.read(authProvider);
    if (!auth.isAuthenticated ||
        auth.tenantSlug == null ||
        auth.token == null) {
      return;
    }
    try {
      final result = await SyncManager.instance.syncAllQueues(
        dio: ref.read(dioProvider),
        tenantSlug: auth.tenantSlug!,
        ownerKey: offlineOwnerKey(userId: auth.userId, token: auth.token!),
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
      if (!mounted || result.syncedCount == 0 && result.failureCount == 0) {
        return;
      }
      OmniSnackbar.show(
        context,
        message: result.failureCount == 0
            ? '${result.syncedCount} transaksi berhasil disinkronkan.'
            : '${result.syncedCount} berhasil, ${result.failureCount} gagal. Periksa antrean sync.',
        icon: result.failureCount == 0
            ? Icons.cloud_done_rounded
            : Icons.error_outline_rounded,
      );
    } catch (error) {
      if (mounted) {
        OmniSnackbar.show(
          context,
          message: 'Sync otomatis gagal: $error',
          icon: Icons.error_outline_rounded,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final userName = auth.userName ?? 'Budi Santoso';
    final initials = _getInitials(userName);
    final tenantName = auth.tenantName ?? 'Gudang Malang (Hub Jatim)';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const OmniAppBar(),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              // 1. Operator Identity Card
              _buildIdentityCard(userName, initials, tenantName),
              const SizedBox(height: 14),

              // 2. Settings Group
              _buildSettingsCard(),
              const SizedBox(height: 16),

              // 3. Action Buttons
              _buildActionButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIdentityCard(
    String userName,
    String initials,
    String tenantName,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Ambient Gradient Header Accent
          Container(
            height: 64,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFEFF6FF),
                  Color(0xFFEEF2FF),
                  Color(0xFFEFF6FF),
                ],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
              border: Border(
                bottom: BorderSide(color: Color(0xFFDBEAFE), width: 0.8),
              ),
            ),
          ),

          // Content overlapping avatar
          Transform.translate(
            offset: const Offset(0, -40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  // Avatar with Live Status Indicator
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.35),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'RobotoMono',
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -2,
                        right: -2,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Name & Verified Icon
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        userName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.verified_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Role & Hub Badges
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      const OmniStatusBadge(
                        label: 'WAREHOUSE STAFF',
                        variant: OmniBadgeVariant.primary,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 12,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              tenantName,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard() {
    final languageCode = ref.watch(appLanguageProvider).languageCode;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PENGATURAN AKUN & SISTEM',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              fontFamily: 'RobotoMono',
              color: AppColors.textMuted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),

          // Bahasa Antarmuka
          _buildSettingsTile(
            icon: Icons.translate_rounded,
            iconColor: AppColors.textSecondary,
            iconBg: const Color(0xFFF1F5F9),
            title: 'Bahasa Antarmuka',
            trailing: SizedBox(
              width: 170,
              child: SearchableDropdownFormField<String>(
                initialValue: languageCode,
                options: const ['id', 'en'],
                labelBuilder: (value) =>
                    value == 'id' ? 'Bahasa Indonesia' : 'English',
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (value) {
                  if (value != null) _setLanguage(value);
                },
              ),
            ),
          ),
          const Divider(height: 14, color: Color(0xFFF1F5F9)),

          // Zona Waktu Gudang
          _buildSettingsTile(
            icon: Icons.schedule_rounded,
            iconColor: AppColors.textSecondary,
            iconBg: const Color(0xFFF1F5F9),
            title: 'Zona Waktu Gudang',
            trailing: const Text(
              'Asia/Jakarta (WIB)',
              style: TextStyle(
                fontSize: 11,
                fontFamily: 'RobotoMono',
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const Divider(height: 14, color: Color(0xFFF1F5F9)),

          // Getar & Beep Scanner Toggle
          _buildSettingsTile(
            icon: Icons.vibration_rounded,
            iconColor: AppColors.success,
            iconBg: AppColors.successLight,
            title: 'Getar & Beep Scanner',
            subtitle: 'Konfirmasi audio saat barcode valid',
            trailing: Switch.adaptive(
              value: _hapticEnabled,
              activeTrackColor: AppColors.primary,
              onChanged: (val) {
                setState(() => _hapticEnabled = val);
                OmniSnackbar.show(
                  context,
                  message: 'Preferensi haptic diperbarui',
                  icon: Icons.volume_up_rounded,
                );
              },
            ),
          ),
          const Divider(height: 14, color: Color(0xFFF1F5F9)),
          _buildSettingsTile(
            icon: Icons.cloud_sync_rounded,
            iconColor: AppColors.primary,
            iconBg: AppColors.primaryLight,
            title: 'Sinkronisasi Otomatis',
            subtitle: 'Kirim antrean saat internet tersedia',
            trailing: Switch.adaptive(
              value: _automaticSyncEnabled,
              activeTrackColor: AppColors.primary,
              onChanged: _isLoadingSyncSetting || _isSavingSyncSetting
                  ? null
                  : _setAutomaticSyncEnabled,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        // Edit Profile Button (Height 48)
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: () => context.go('/more/profile/edit'),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text(
              'Edit Informasi Profil & Kontak',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Logout Button (Height 48)
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () => _showLogoutModal(context),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text(
              'Keluar dari Akun (Logout)',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.dangerLight,
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.dangerBorder),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showLogoutModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.dangerLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: AppColors.danger,
                  size: 24,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Konfirmasi Keluar',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Pastikan semua data transaksi lokal Isar telah tersinkronisasi sebelum keluar dari aplikasi.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: TextButton(
                        onPressed: () => Navigator.of(dialogCtx).pop(),
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xFFF1F5F9),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Batal',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.of(dialogCtx).pop();
                          await ref.read(authProvider.notifier).logout();
                          if (context.mounted) {
                            OmniSnackbar.show(
                              context,
                              message:
                                  'Sesi diakhiri. Kembali ke Login Tenant.',
                              icon: Icons.logout_rounded,
                            );
                            context.go('/home');
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.danger,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Ya, Logout',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts[0].isEmpty) return 'BS';
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}

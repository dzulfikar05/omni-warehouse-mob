import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omni_warehouse_mob/core/api/api_exception.dart';
import 'package:omni_warehouse_mob/core/offline/offline_db.dart';
import 'package:omni_warehouse_mob/features/inbound/inbound_repository.dart';
import 'package:omni_warehouse_mob/features/outbound/outbound_repository.dart';
import 'package:omni_warehouse_mob/features/stock_opname/stock_opname_repository.dart';
import 'package:omni_warehouse_mob/features/stock_transfer/transfer_transaction_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    await OfflineDb.init(
      factory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
      initializeHive: false,
    );
  });

  test('all transaction list APIs serve their last successful snapshot offline',
      () async {
    const ownerKey = 'user:list-snapshot';
    const tenantSlug = 'tenant-list-snapshot';
    final inbound = {
      'data': {
        'manifests': {
          'data': [
            {
              'manifest_code': 'IN-100',
              'supplier_name': 'Supplier A',
              'total_units': 5,
              'status': 'RECEIVING',
            },
          ],
        },
        'summary': {'total': 1},
      },
    };
    final outbound = {
      'success': true,
      'data': {
        'manifests': {
          'data': [
            {
              'manifest_code': 'OUT-100',
              'customer': {'name': 'Customer A'},
              'status': 'PENDING',
              'items': [],
            },
          ],
        },
        'summary': {'total': 1},
      },
    };
    final transfer = {
      'success': true,
      'data': {
        'transfers': [
          {
            'transfer_code': 'TR-100',
            'status': 'COMPLETED',
            'items': [
              {'sku_id': 3, 'sku_code': 'SKU-3', 'quantity': 2},
            ],
          },
        ],
      },
    };
    final opname = {
      'success': true,
      'data': {
        'data': [
          {
            'id': 7,
            'session_code': 'SOP-7',
            'status': 'COUNTING',
            'warehouse_name': 'Warehouse A',
            'total_items': 2,
            'counted_items': 1,
          },
        ],
        'current_page': 1,
        'last_page': 1,
        'total': 1,
      },
    };

    final inboundRepository = ApiInboundRepository(
      _dioWithResponse(inbound),
      ownerKey: ownerKey,
    );
    expect(
      (await inboundRepository.getManifests(tenantSlug)).manifests.single.code,
      'IN-100',
    );
    expect(
      (await ApiInboundRepository(
        _offlineDio(),
        ownerKey: ownerKey,
      ).getManifests(tenantSlug))
          .manifests
          .single
          .code,
      'IN-100',
    );

    final outboundRepository = ApiOutboundRepository(
      _dioWithResponse(outbound),
      ownerKey: ownerKey,
    );
    expect(
      (await outboundRepository.getManifests(tenantSlug)).manifests.single.code,
      'OUT-100',
    );
    expect(
      (await ApiOutboundRepository(
        _offlineDio(),
        ownerKey: ownerKey,
      ).getManifests(tenantSlug))
          .manifests
          .single
          .code,
      'OUT-100',
    );

    final transferRepository = ApiTransferTransactionRepository(
      _dioWithResponse(transfer),
      ownerKey: ownerKey,
    );
    final onlineTransfers =
        await transferRepository.getTransactions(tenantSlug);
    expect(onlineTransfers.transactions.single.code, 'TR-100');
    expect(onlineTransfers.transactions.single.items.single.sku, 'SKU-3');
    final cachedTransfers = await ApiTransferTransactionRepository(
      _offlineDio(),
      ownerKey: ownerKey,
    ).getTransactions(tenantSlug);
    expect(cachedTransfers.transactions.single.code, 'TR-100');
    expect(cachedTransfers.transactions.single.items.single.sku, 'SKU-3');

    final opnameRepository = ApiStockOpnameRepository(
      _dioWithResponse(opname),
      ownerKey: ownerKey,
    );
    expect(
      (await opnameRepository.getSessions(tenantSlug))
          .sessions
          .single
          .sessionCode,
      'SOP-7',
    );
    expect(
      (await ApiStockOpnameRepository(
        _offlineDio(),
        ownerKey: ownerKey,
      ).getSessions(tenantSlug))
          .sessions
          .single
          .sessionCode,
      'SOP-7',
    );
    final offlineOpnameRepository = OfflineStockOpnameRepository(
      api: ApiStockOpnameRepository(_offlineDio(), ownerKey: ownerKey),
      dio: _offlineDio(),
      ownerKey: ownerKey,
      authToken: 'test-token',
      operatorName: 'Operator A',
    );
    expect(
      (await offlineOpnameRepository.getSessions(tenantSlug))
          .sessions
          .single
          .sessionCode,
      'SOP-7',
    );
  });

  test('transaction list APIs expose pagination for background preloading',
      () async {
    const tenantSlug = 'tenant-background-preload';
    const ownerKey = 'user:background-preload';

    final inbound = await ApiInboundRepository(
      _dioWithResponse({
        'data': {
          'manifests': {
            'data': [],
            'current_page': 1,
            'last_page': 3,
          },
        },
      }),
      ownerKey: ownerKey,
    ).getManifests(tenantSlug);
    expect(inbound.currentPage, 1);
    expect(inbound.lastPage, 3);

    final outbound = await ApiOutboundRepository(
      _dioWithResponse({
        'success': true,
        'data': {
          'manifests': {
            'data': [],
            'current_page': 1,
            'last_page': 4,
          },
        },
      }),
      ownerKey: ownerKey,
    ).getManifests(tenantSlug);
    expect(outbound.currentPage, 1);
    expect(outbound.lastPage, 4);

    final transfer = await ApiTransferTransactionRepository(
      _dioWithResponse({
        'success': true,
        'data': {
          'transfers': {
            'data': [],
            'current_page': 1,
            'last_page': 5,
          },
        },
      }),
      ownerKey: ownerKey,
    ).getTransactions(tenantSlug);
    expect(transfer.currentPage, 1);
    expect(transfer.lastPage, 5);
  });

  test('offline lists combine snapshots from all preloaded pages', () async {
    const tenantSlug = 'tenant-cached-pages';
    const ownerKey = 'user:cached-pages';
    final inboundPages = [
      {
        'data': {
          'manifests': {
            'data': [
              {'manifest_code': 'LOCAL-IN-1', 'status': 'RECEIVING'},
            ],
            'current_page': 1,
            'last_page': 2,
          },
        },
      },
      {
        'data': {
          'manifests': {
            'data': [
              {'manifest_code': 'LOCAL-IN-2', 'status': 'RECEIVING'},
            ],
            'current_page': 2,
            'last_page': 2,
          },
        },
      },
    ];
    final outboundPages = [
      {
        'success': true,
        'data': {
          'manifests': {
            'data': [
              {'manifest_code': 'LOCAL-OUT-1', 'status': 'PENDING'},
            ],
            'current_page': 1,
            'last_page': 2,
          },
        },
      },
      {
        'success': true,
        'data': {
          'manifests': {
            'data': [
              {'manifest_code': 'LOCAL-OUT-2', 'status': 'PENDING'},
            ],
            'current_page': 2,
            'last_page': 2,
          },
        },
      },
    ];
    final transferPages = [
      {
        'success': true,
        'data': {
          'transfers': {
            'data': [
              {'transfer_code': 'TR-CACHE-1', 'status': 'COMPLETED'},
            ],
            'current_page': 1,
            'last_page': 2,
          },
        },
      },
      {
        'success': true,
        'data': {
          'transfers': {
            'data': [
              {'transfer_code': 'TR-CACHE-2', 'status': 'COMPLETED'},
            ],
            'current_page': 2,
            'last_page': 2,
          },
        },
      },
    ];

    final inboundOnline = ApiInboundRepository(
      _dioWithResponse(inboundPages[0]),
      ownerKey: ownerKey,
    );
    await inboundOnline.getManifests(tenantSlug);
    await ApiInboundRepository(
      _dioWithResponse(inboundPages[1]),
      ownerKey: ownerKey,
    ).getManifests(tenantSlug, filters: {'page': 2});
    final inboundOffline = await ApiInboundRepository(
      _offlineDio(),
      ownerKey: ownerKey,
    ).getManifests(tenantSlug);
    expect(
      inboundOffline.manifests.map((manifest) => manifest.code),
      ['LOCAL-IN-1', 'LOCAL-IN-2'],
    );

    final outboundOnline = ApiOutboundRepository(
      _dioWithResponse(outboundPages[0]),
      ownerKey: ownerKey,
    );
    await outboundOnline.getManifests(tenantSlug);
    await ApiOutboundRepository(
      _dioWithResponse(outboundPages[1]),
      ownerKey: ownerKey,
    ).getManifests(tenantSlug, filters: {'page': 2});
    final outboundOffline = await ApiOutboundRepository(
      _offlineDio(),
      ownerKey: ownerKey,
    ).getManifests(tenantSlug);
    expect(
      outboundOffline.manifests.map((manifest) => manifest.code),
      ['LOCAL-OUT-1', 'LOCAL-OUT-2'],
    );

    final transferOnline = ApiTransferTransactionRepository(
      _dioWithResponse(transferPages[0]),
      ownerKey: ownerKey,
    );
    await transferOnline.getTransactions(tenantSlug);
    await ApiTransferTransactionRepository(
      _dioWithResponse(transferPages[1]),
      ownerKey: ownerKey,
    ).getTransactions(tenantSlug, filters: {'page': 2});
    final transferOffline = await ApiTransferTransactionRepository(
      _offlineDio(),
      ownerKey: ownerKey,
    ).getTransactions(tenantSlug, filters: {'search': 'TR-CACHE-2'});
    expect(
      transferOffline.transactions.map((transaction) => transaction.code),
      ['TR-CACHE-2'],
    );
  });

  test('inbound and outbound manifest details are available offline', () async {
    const ownerKey = 'user:detail-snapshot';
    const tenantSlug = 'tenant-detail-snapshot';
    final inboundDetail = {
      'data': {
        'manifest': {'manifest_code': 'IN-DETAIL', 'status': 'RECEIVING'},
        'items': [
          {
            'id': 12,
            'sku_id': 3,
            'product_name': 'Produk inbound',
            'po_qty': 4
          },
        ],
        'available_locations': [
          {'id': 2, 'rack_code': 'R-02'},
        ],
      },
    };
    final inbound = ApiInboundRepository(
      _dioWithResponse(inboundDetail),
      ownerKey: ownerKey,
    );
    await inbound.getManifestDetail(tenantSlug, 'IN-DETAIL');
    final cachedInbound = await ApiInboundRepository(
      _offlineDio(),
      ownerKey: ownerKey,
    ).getManifestDetail(tenantSlug, 'IN-DETAIL');
    expect(cachedInbound.manifest.code, 'IN-DETAIL');
    expect(cachedInbound.items.single.name, 'Produk inbound');
    expect(cachedInbound.locations.single.rackCode, 'R-02');

    final outboundDetail = {
      'success': true,
      'data': {
        'manifest': {
          'manifest_code': 'OUT-DETAIL',
          'customer': {'name': 'Customer detail'},
        },
        'items': [
          {
            'id': 7,
            'sku_id': 5,
            'product_name': 'Produk outbound',
            'so_qty': 2
          },
        ],
        'locations': [
          {'id': 9, 'rack_code': 'R-09'},
        ],
      },
    };
    final outbound = ApiOutboundRepository(
      _dioWithResponse(outboundDetail),
      ownerKey: ownerKey,
    );
    await outbound.getManifestDetail(tenantSlug, 'OUT-DETAIL');
    final cachedOutbound = await ApiOutboundRepository(
      _offlineDio(),
      ownerKey: ownerKey,
    ).getManifestDetail(tenantSlug, 'OUT-DETAIL');
    expect(cachedOutbound.manifest.code, 'OUT-DETAIL');
    expect(cachedOutbound.items.single.name, 'Produk outbound');
    expect(cachedOutbound.locations.single.rackCode, 'R-09');
  });

  test('listing preloads inbound, outbound, and opname details for offline use',
      () async {
    const ownerKey = 'user:eager-detail-cache';
    const tenantSlug = 'tenant-eager-detail-cache';

    final inboundList = {
      'data': {
        'manifests': {
          'data': [
            {'manifest_code': 'IN-PREFETCH', 'status': 'RECEIVING'},
          ],
        },
      },
    };
    final inboundDetail = {
      'data': {
        'manifest': {'manifest_code': 'IN-PREFETCH', 'status': 'RECEIVING'},
        'items': [
          {'id': 12, 'sku_id': 3, 'product_name': 'Inbound', 'po_qty': 4},
        ],
        'available_locations': [
          {'id': 2, 'rack_code': 'R-02'},
        ],
      },
    };
    final inboundRequests = <String>[];
    await ApiInboundRepository(
      _dioWithPathResponses(
        {
          '/manifests/IN-PREFETCH': inboundDetail,
          '/$tenantSlug/inbound/': inboundList,
        },
        requests: inboundRequests,
      ),
      ownerKey: ownerKey,
    ).getManifests(tenantSlug);
    expect(inboundRequests,
        contains('/$tenantSlug/inbound/manifests/IN-PREFETCH'));
    final cachedInbound = await ApiInboundRepository(
      _offlineDio(),
      ownerKey: ownerKey,
    ).getManifestDetail(tenantSlug, 'IN-PREFETCH');
    expect(cachedInbound.items.single.name, 'Inbound');

    final outboundList = {
      'success': true,
      'data': {
        'manifests': {
          'data': [
            {'manifest_code': 'OUT-PREFETCH', 'status': 'PENDING'},
          ],
        },
      },
    };
    final outboundDetail = {
      'success': true,
      'data': {
        'manifest': {'manifest_code': 'OUT-PREFETCH', 'status': 'PENDING'},
        'items': [
          {'id': 7, 'sku_id': 5, 'product_name': 'Outbound', 'so_qty': 2},
        ],
        'locations': [
          {'id': 9, 'rack_code': 'R-09'},
        ],
      },
    };
    final outboundRequests = <String>[];
    await ApiOutboundRepository(
      _dioWithPathResponses(
        {
          '/manifests/OUT-PREFETCH': outboundDetail,
          '/$tenantSlug/outbound/': outboundList,
        },
        requests: outboundRequests,
      ),
      ownerKey: ownerKey,
    ).getManifests(tenantSlug);
    expect(
      outboundRequests,
      contains('/$tenantSlug/outbound/manifests/OUT-PREFETCH'),
    );
    final cachedOutbound = await ApiOutboundRepository(
      _offlineDio(),
      ownerKey: ownerKey,
    ).getManifestDetail(tenantSlug, 'OUT-PREFETCH');
    expect(cachedOutbound.items.single.name, 'Outbound');

    const sessionCode = 'SOP-PREFETCH';
    final opnameList = {
      'success': true,
      'data': {
        'data': [
          {
            'id': 71,
            'session_code': sessionCode,
            'status': 'COUNTING',
            'warehouse_name': 'Warehouse A',
            'total_items': 1,
            'counted_items': 0,
          },
        ],
        'current_page': 1,
        'last_page': 1,
        'total': 1,
      },
    };
    final opnameDetail = {
      'success': true,
      'data': {
        'session': {
          'id': 71,
          'session_code': sessionCode,
          'status': 'COUNTING',
          'warehouse_name': 'Warehouse A',
        },
        'items': [
          {
            'item_id': 17,
            'sku_code': 'SKU-17',
            'product_name': 'Opname item',
            'physical_qty': null,
          },
        ],
      },
    };
    final opnameRequests = <String>[];
    final onlineOpname = _dioWithPathResponses(
      {
        '/sessions/71': opnameDetail,
        '/$tenantSlug/stock-opname': opnameList,
      },
      requests: opnameRequests,
    );
    final opnameRepository = OfflineStockOpnameRepository(
      api: ApiStockOpnameRepository(onlineOpname, ownerKey: ownerKey),
      dio: onlineOpname,
      ownerKey: ownerKey,
      authToken: 'test-token',
      operatorName: 'Operator A',
    );
    await opnameRepository.getSessions(tenantSlug);
    expect(opnameRequests, contains('/$tenantSlug/stock-opname/sessions/71'));

    final cachedOpnameRepository = OfflineStockOpnameRepository(
      api: ApiStockOpnameRepository(_offlineDio(), ownerKey: ownerKey),
      dio: _offlineDio(),
      ownerKey: ownerKey,
      authToken: 'test-token',
      operatorName: 'Operator A',
    );
    final cachedSession = await cachedOpnameRepository.getSessionDetail(
      tenantSlug,
      sessionId: 71,
      sessionCode: sessionCode,
    );
    expect(cachedSession.items.single.name, 'Opname item');
  });

  test('outbound listing reports details that failed background caching',
      () async {
    const ownerKey = 'user:outbound-prefetch-retry';
    const tenantSlug = 'tenant-outbound-prefetch-retry';
    final dio = Dio(BaseOptions(baseUrl: 'https://wms.test/api'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (options.path.endsWith('/outbound/')) {
            handler.resolve(
              Response<dynamic>(
                requestOptions: options,
                data: {
                  'success': true,
                  'data': {
                    'manifests': {
                      'data': [
                        {
                          'manifest_code': 'OUT-RETRY',
                          'status': 'PENDING',
                        },
                      ],
                    },
                  },
                },
              ),
            );
            return;
          }
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.connectionError,
              error: const NetworkException('backend offline'),
            ),
          );
        },
      ),
    );

    final result = await ApiOutboundRepository(
      dio,
      ownerKey: ownerKey,
    ).getManifests(tenantSlug);

    expect(result.detailsCached, isFalse);
    expect(result.manifests.single.code, 'OUT-RETRY');
  });

  test('transfer and stock opname lists open empty while offline with no cache',
      () async {
    const tenantSlug = 'tenant-empty-offline';
    const ownerKey = 'user:empty-offline';
    final dio = _offlineDio();

    final outboundNotifier = OutboundNotifier(
      repository: ApiOutboundRepository(dio, ownerKey: ownerKey),
      tenantSlug: tenantSlug,
      ownerKey: ownerKey,
    );
    await outboundNotifier.loadManifests();
    expect(outboundNotifier.state, isEmpty);

    final transferRepository = OfflineTransferTransactionRepository(
      api: ApiTransferTransactionRepository(dio, ownerKey: ownerKey),
      dio: dio,
      ownerKey: ownerKey,
      authToken: 'test-token',
      operatorName: 'Operator A',
    );
    expect(
      (await transferRepository.getTransactions(tenantSlug)).transactions,
      isEmpty,
    );

    final opnameRepository = OfflineStockOpnameRepository(
      api: ApiStockOpnameRepository(dio, ownerKey: ownerKey),
      dio: dio,
      ownerKey: ownerKey,
      authToken: 'test-token',
      operatorName: 'Operator A',
    );
    expect(
      (await opnameRepository.getSessions(tenantSlug)).sessions,
      isEmpty,
    );
  });

  test('inbound master options used by detail screens fall back to cache',
      () async {
    const tenantSlug = 'tenant-inbound-detail-options';
    const ownerKey = 'user:inbound-detail-options';
    await OfflineDb.cacheInboundOptions(
      tenantSlug: tenantSlug,
      ownerKey: ownerKey,
      options: {
        'suppliers': [
          {'id': 8, 'code': 'SUP-8', 'name': 'Supplier 8'},
        ],
        'products': [
          {
            'id': 10,
            'sku_id': 11,
            'sku': 'SKU-11',
            'name': 'Product 11',
            'barcode': 'B-11',
          },
        ],
        'available_racks': ['R-01'],
      },
    );

    final options = await ApiInboundRepository(
      _offlineDio(),
      ownerKey: ownerKey,
    ).getMasterOptions(tenantSlug);

    expect(options.suppliers.single.name, 'Supplier 8');
    expect(options.products.single.sku, 'SKU-11');
    expect(options.availableRacks, ['R-01']);
  });
}

Dio _dioWithResponse(Object responseData) {
  final dio = Dio(BaseOptions(baseUrl: 'https://wms.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) => handler.resolve(
        Response<dynamic>(
          requestOptions: options,
          data: responseData,
        ),
      ),
    ),
  );
  return dio;
}

Dio _dioWithPathResponses(
  Map<String, Object> responses, {
  List<String>? requests,
}) {
  final dio = Dio(BaseOptions(baseUrl: 'https://wms.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        requests?.add(options.path);
        final match = responses.entries.firstWhere(
          (entry) => options.path.contains(entry.key),
        );
        handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            data: match.value,
          ),
        );
      },
    ),
  );
  return dio;
}

Dio _offlineDio() {
  final dio = Dio(BaseOptions(baseUrl: 'https://wms.test/api'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) => handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          error: const NetworkException('offline'),
        ),
      ),
    ),
  );
  return dio;
}

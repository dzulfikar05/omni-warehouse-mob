import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:omni_warehouse_mob/features/dashboard/dashboard_repository.dart';
import 'package:omni_warehouse_mob/features/dashboard/dashboard_screen.dart';
import 'package:omni_warehouse_mob/shared/widgets/omni_bottom_nav.dart';
import 'package:omni_warehouse_mob/shared/widgets/omni_feature_menu.dart';

void main() {
  test('dashboard reads the global summary endpoint response', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://wms.test/api'));
    RequestOptions? request;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options;
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              data: {
                'status': 'success',
                'message': 'ok',
                'data': {
                  'kpi': {
                    'active_inbound_count': 4,
                    'active_outbound_count': 2,
                    'pending_transfer_count': 3,
                    'active_opname_count': 1,
                    'offline_queue_count': 0,
                  },
                  'tasks': [
                    {
                      'id': '31',
                      'type': 'inbound',
                      'status': 'receiving',
                      'badge_label': 'RECEIVING',
                      'code': 'PO-123',
                      'title': 'Supplier A',
                      'subtitle': '2 SKU • Dock Bay 1',
                      'progress_current': 2,
                      'progress_total': 5,
                      'location': 'Dock Bay 1',
                      'route': '/inbound/PO-123',
                    },
                  ],
                  'is_online': true,
                  'pending_sync_count': 0,
                },
              },
            ),
          );
        },
      ),
    );

    final summary = await ApiDashboardRepository(dio).getSummary();

    expect(request?.path, '/dashboard/summary');
    expect(summary.kpi.activeInboundCount, 4);
    expect(summary.kpi.pendingTransferCount, 3);
    expect(summary.tasks.single.progressTotal, 5);
    expect(summary.toJson(), isNot(contains('shift_name')));
  });

  testWidgets(
      'dashboard shows sync overview and routes quick action to inbound', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/dashboard',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => OmniBottomNav(shell: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/dashboard',
                  builder: (context, state) => const DashboardScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/inbound',
                  builder: (context, state) => const Scaffold(
                    body: Center(child: Text('Inbound destination')),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/scanner',
                  builder: (context, state) => const Scaffold(
                    body: Center(child: Text('Scanner destination')),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/outbound',
                  builder: (context, state) => const Scaffold(
                    body: Center(child: Text('Outbound destination')),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/more',
                  builder: (context, state) => const OmniFeaturePage(),
                  routes: [
                    GoRoute(
                      path: 'transfer',
                      builder: (context, state) => const Scaffold(
                        body: Center(child: Text('Transfer destination')),
                      ),
                    ),
                    GoRoute(
                      path: 'opname',
                      builder: (context, state) => const Scaffold(
                        body: Center(child: Text('Opname destination')),
                      ),
                    ),
                    GoRoute(
                      path: 'sync',
                      builder: (context, state) => const Scaffold(
                        body: Center(child: Text('Sync destination')),
                      ),
                    ),
                    GoRoute(
                      path: 'profile',
                      builder: (context, state) => const Scaffold(
                        body: Center(child: Text('Profile destination')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dashboardDataSourceProvider.overrideWithValue(
            MockDashboardRepository(),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();

    expect(find.text('Status Sinkronisasi'), findsOneWidget);
    expect(find.text('Pindai Barcode Transaksi'), findsNothing);
    expect(find.text('INBOUND AKTIF'), findsOneWidget);
    await tester.tap(find.text('Buka').first);
    await tester.pumpAndSettle();
    expect(find.text('Sync destination'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Tugas Lapangan Hari Ini'), findsOneWidget);

    await tester.tap(find.text('Inbound'));
    await tester.pumpAndSettle();

    expect(find.text('Inbound destination'), findsOneWidget);

    await tester.tap(find.text('Lainnya'));
    await tester.pumpAndSettle();

    expect(find.text('Fitur Lainnya'), findsOneWidget);
    expect(find.text('Transfer Stok'), findsOneWidget);

    await tester.tap(find.text('Transfer Stok'));
    await tester.pumpAndSettle();

    expect(find.text('Transfer destination'), findsOneWidget);
  });

  testWidgets('bottom navigation fits and Lainnya opens as a page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/dashboard',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => OmniBottomNav(shell: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/dashboard',
                  builder: (context, state) => const Scaffold(
                    body: Center(child: Text('Dashboard destination')),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/inbound',
                  builder: (context, state) => const Scaffold(
                    body: Center(child: Text('Inbound destination')),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/scanner',
                  builder: (context, state) => const Scaffold(
                    body: Center(child: Text('Scanner destination')),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/outbound',
                  builder: (context, state) => const Scaffold(
                    body: Center(child: Text('Outbound destination')),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/more',
                  builder: (context, state) => const OmniFeaturePage(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Inbound'), findsOneWidget);
    expect(find.text('Scan'), findsNothing);
    expect(find.text('Outbound'), findsOneWidget);
    expect(find.text('Lainnya'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Lainnya'));
    await tester.pumpAndSettle();
    expect(find.byType(OmniFeaturePage), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Scanner'), findsNothing);
    expect(find.text('Transfer Stok'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

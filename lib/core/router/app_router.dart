import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/fuel_log/presentation/screens/fuel_log_list_screen.dart';
import '../../features/fuel_log/presentation/screens/fuel_log_form_screen.dart';
import '../../features/fuel_log/presentation/screens/expense_report_screen.dart';
import '../../features/fuel_log/data/fuel_log.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/settings/presentation/screens/privacy_policy_screen.dart';
import '../../features/settings/presentation/screens/data_management_screen.dart';
import '../../features/station/presentation/screens/station_detail_screen.dart';
import '../../features/station/presentation/screens/station_list_screen.dart';
import '../../features/vehicle/presentation/screens/vehicle_form_screen.dart';
import '../../features/vehicle/presentation/screens/vehicle_list_screen.dart';
import '../../features/vehicle/data/vehicle.dart';
import '../widgets/main_shell.dart';
import 'app_route_names.dart';

abstract final class AppRouter {
  static final GoRouter router = createRouter();

  static GoRouter createRouter({String initialLocation = '/stations'}) {
    final rootKey = GlobalKey<NavigatorState>();
    return GoRouter(
      navigatorKey: rootKey,
      initialLocation: initialLocation,
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => MainShell(navigationShell: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/stations',
                  name: AppRouteNames.stations,
                  builder: (context, state) => const StationListScreen(),
                  routes: [
                    GoRoute(
                      path: ':id',
                      name: AppRouteNames.stationDetail,
                      parentNavigatorKey: rootKey,
                      builder: (context, state) => StationDetailScreen(
                        stationId: state.pathParameters['id'] ?? '',
                      ),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/fuel-logs',
                  name: AppRouteNames.fuelLogs,
                  builder: (context, state) => const FuelLogListScreen(),
                  routes: [
                    GoRoute(
                      path: 'add',
                      name: AppRouteNames.fuelLogAdd,
                      parentNavigatorKey: rootKey,
                      builder: (context, state) => FuelLogFormScreen(
                        log: state.extra is FuelLog
                            ? state.extra as FuelLog
                            : null,
                        station: state.extra is FuelStationOption
                            ? state.extra as FuelStationOption
                            : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/vehicles',
                  name: AppRouteNames.vehicles,
                  builder: (context, state) => const VehicleListScreen(),
                  routes: [
                    GoRoute(
                      path: 'add',
                      name: AppRouteNames.vehicleAdd,
                      parentNavigatorKey: rootKey,
                      builder: (context, state) {
                        return VehicleFormScreen(
                          vehicle: state.extra as Vehicle?,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/expense-report',
                  name: AppRouteNames.expenseReport,
                  builder: (context, state) => const ExpenseReportScreen(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/settings',
          name: AppRouteNames.settings,
          builder: (context, state) => const SettingsScreen(),
          routes: [
            GoRoute(
              path: 'data',
              name: AppRouteNames.dataManagement,
              builder: (context, state) => const DataManagementScreen(),
            ),
            GoRoute(
              path: 'privacy',
              name: AppRouteNames.privacy,
              builder: (context, state) => const PrivacyPolicyScreen(),
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('Halaman tidak ditemukan')),
        body: Center(
          child: TextButton(
            onPressed: () => context.goNamed(AppRouteNames.stations),
            child: const Text('Kembali ke daftar SPBU'),
          ),
        ),
      ),
    );
  }
}

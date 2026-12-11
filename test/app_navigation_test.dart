import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:q_fuel/core/database/app_database.dart';
import 'package:q_fuel/core/router/app_router.dart';
import 'package:q_fuel/core/theme/app_theme.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log_repository.dart';
import 'package:q_fuel/features/station/presentation/widgets/station_card.dart';
import 'package:q_fuel/features/vehicle/data/vehicle.dart';
import 'package:q_fuel/features/vehicle/data/vehicle_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'station_test_support.dart';

class _EmptyVehicles extends VehicleRepository {
  _EmptyVehicles() : super(AppDatabase(factory: databaseFactoryFfi));

  @override
  Future<List<Vehicle>> list() async => [];
}

class _TestApp extends StatelessWidget {
  const _TestApp(this.router);
  final GoRouter router;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<VehicleRepository>(create: (_) => _EmptyVehicles()),
      RepositoryProvider<FuelLogRepository>(create: (_) => _EmptyLogs()),
    ],
    child: StationTestProviders(
      child: MaterialApp.router(
        theme: AppTheme.lightTheme,
        routerConfig: router,
      ),
    ),
  );
}

class _EmptyLogs extends FuelLogRepository {
  _EmptyLogs() : super(AppDatabase(factory: databaseFactoryFfi));
  @override
  Future<FuelLogPage> list(DateTime month, {int? vehicleId}) async =>
      const FuelLogPage([], 0, 0, 0);
}

void main() {
  late GoRouter router;
  setUp(() => router = AppRouter.createRouter());
  tearDown(() => router.dispose());

  testWidgets('Buka langsung SPBU dan tiga tab tanpa akun', (tester) async {
    await tester.pumpWidget(_TestApp(router));
    await tester.pumpAndSettle();
    expect(find.text('Daftar SPBU'), findsOneWidget);
    expect(find.text('Masuk'), findsNothing);
    expect(find.text('Reservasi'), findsNothing);
    expect(find.text('Notifikasi'), findsNothing);
    await tester.tap(find.text('Catatan BBM'));
    await tester.pumpAndSettle();
    expect(find.text('Ringkasan bulan terpilih'), findsOneWidget);
    await tester.tap(find.text('Kendaraan'));
    await tester.pumpAndSettle();
    expect(find.text('Kelola Kendaraan'), findsOneWidget);
    expect(find.text('Belum Ada Kendaraan'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      ConstrainedBox(
        constraints: const BoxConstraints.tightFor(width: 0, height: 0),
      ),
    );
  });

  testWidgets('Pencarian dan tab asal terjaga setelah detail dan informasi', (
    tester,
  ) async {
    await tester.pumpWidget(_TestApp(router));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'MT Haryono');
    await tester.pump();
    expect(find.byType(StationCard), findsOneWidget);
    await tester.ensureVisible(find.byType(StationCard));
    await tester.tap(find.byType(StationCard));
    await tester.pumpAndSettle();
    expect(find.text('Detail SPBU'), findsOneWidget);
    expect(find.text('SPBU Pertamina MT Haryono'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(StationCard), findsOneWidget);
    await tester.tap(find.text('Catatan BBM'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tentang aplikasi dan lisensi'));
    await tester.pumpAndSettle();
    expect(find.text('Informasi aplikasi'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Ringkasan bulan terpilih'), findsOneWidget);
    await tester.tap(find.text('SPBU'));
    await tester.pumpAndSettle();
    expect(find.byType(StationCard), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      ConstrainedBox(
        constraints: const BoxConstraints.tightFor(width: 0, height: 0),
      ),
    );
  });

  testWidgets('ID SPBU salah dan rute lama ditangani tanpa data pengganti', (
    tester,
  ) async {
    await tester.pumpWidget(_TestApp(router));
    router.go('/stations/tidak-ada');
    await tester.pumpAndSettle();
    expect(find.text('SPBU tidak ditemukan'), findsOneWidget);
    expect(find.text('SPBU Karang Joang'), findsNothing);
    router.go('/login');
    await tester.pumpAndSettle();
    expect(find.text('Halaman tidak ditemukan'), findsOneWidget);
    await tester.tap(find.text('Kembali ke daftar SPBU'));
    await tester.pumpAndSettle();
    expect(find.text('Daftar SPBU'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      ConstrainedBox(
        constraints: const BoxConstraints.tightFor(width: 0, height: 0),
      ),
    );
  });

  testWidgets('Privasi offline dapat dibaca dengan teks besar dan kembali', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(_TestApp(router));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    router.go('/settings');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Kebijakan Privasi'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Kebijakan Privasi'));
    await tester.pumpAndSettle();
    expect(find.text('Kebijakan Privasi Q-Fuel'), findsOneWidget);
    expect(find.textContaining('Hadri Harazit'), findsOneWidget);
    expect(find.textContaining('hadri@pemasukan.me'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Kontak'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Kontak'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Informasi aplikasi'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      ConstrainedBox(
        constraints: const BoxConstraints.tightFor(width: 0, height: 0),
      ),
    );
  });
}

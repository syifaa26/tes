import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_fuel/core/router/app_router.dart';
import 'package:q_fuel/core/services/location_service.dart';
import 'package:q_fuel/core/services/station_actions.dart';
import 'package:q_fuel/core/theme/app_theme.dart';
import 'package:q_fuel/core/widgets/qfuel_text_field.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log_repository.dart';
import 'package:q_fuel/features/station/data/station.dart';
import 'package:q_fuel/features/station/presentation/widgets/station_card.dart';
import 'package:q_fuel/features/vehicle/data/vehicle_repository.dart';
import 'fuel_log_test_support.dart';
import 'station_test_support.dart';

class _Actions extends StationActions {
  _Actions() : super(launch: (_) async => false);
  bool copied = false;
  @override
  Future<void> copyStation(Station station) async {
    copied = true;
  }
}

class _Logs extends TestFuelLogs {
  @override
  Future<List<FuelStationOption>> stations() async =>
      (await TestStations().list())
          .map((s) => FuelStationOption(s.id, s.name))
          .toList();
}

Future<void> _press(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> _field(WidgetTester tester, String label, String value) async {
  final field = find.descendant(
    of: find.widgetWithText(QFuelTextField, label),
    matching: find.byType(TextFormField),
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
}

void main() {
  testWidgets(
    'favorit detail memperbarui daftar, pencarian terjaga dan tanpa lokasi otomatis',
    (tester) async {
      final location = TestLocation();
      final router = AppRouter.createRouter();
      await tester.pumpWidget(
        StationTestProviders(
          location: location,
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(location.calls, 0);
      await tester.enterText(find.byType(TextFormField), 'MT Haryono');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(StationCard));
      await tester.tap(find.byType(StationCard));
      await tester.pumpAndSettle();
      await _press(tester, 'Tambah favorit');
      expect(find.text('Hapus favorit'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('MT Haryono'), findsOneWidget);
      await _press(tester, 'Favorit saja');
      expect(find.byType(StationCard), findsOneWidget);
      await tester.tap(find.byTooltip('Hapus pencarian'));
      await tester.pumpAndSettle();
      expect(find.byType(StationCard), findsOneWidget);
      expect(location.calls, 0);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        ConstrainedBox(
          constraints: const BoxConstraints.tightFor(width: 0, height: 0),
        ),
      );
      router.dispose();
    },
  );

  testWidgets(
    'izin ditolak tidak memblokir pencarian dan jarak muncul setelah coba lagi',
    (tester) async {
      final location = TestLocation()..failure = LocationIssue.denied;
      final router = AppRouter.createRouter();
      await tester.pumpWidget(
        StationTestProviders(
          location: location,
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _press(tester, 'SPBU Terdekat');
      expect(find.textContaining('Izin lokasi ditolak'), findsOneWidget);
      expect(find.textContaining('km · garis lurus'), findsNothing);
      await tester.scrollUntilVisible(
        find.byType(TextFormField),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(find.byType(TextFormField), 'Utara');
      await tester.pumpAndSettle();
      expect(find.byType(StationCard), findsOneWidget);
      location.failure = null;
      await _press(tester, 'SPBU Terdekat');
      expect(location.calls, 2);
      expect(find.textContaining('km · garis lurus'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        ConstrainedBox(
          constraints: const BoxConstraints.tightFor(width: 0, height: 0),
        ),
      );
      router.dispose();
    },
  );

  testWidgets(
    'navigasi gagal punya salin; konteks SPBU bertahan setelah tambah kendaraan',
    (tester) async {
      final logs = _Logs();
      final vehicles = TestVehicles();
      final actions = _Actions();
      final router = AppRouter.createRouter(
        initialLocation: '/stations/osm-way-573408974',
      );
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<FuelLogRepository>.value(value: logs),
            RepositoryProvider<VehicleRepository>.value(value: vehicles),
          ],
          child: StationTestProviders(
            actions: actions,
            child: MaterialApp.router(
              theme: AppTheme.lightTheme,
              routerConfig: router,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _press(tester, 'Buka navigasi');
      expect(find.textContaining('Navigasi gagal dibuka'), findsOneWidget);
      await _press(tester, 'Salin lokasi');
      expect(actions.copied, isTrue);
      await _press(tester, 'Catat Pengisian');
      expect(find.text('SPBU Pertamina MT Haryono'), findsWidgets);
      await _field(tester, 'Liter', '2,5');
      await _field(tester, 'Pembayaran (Rp)', '25000');
      await _field(tester, 'Odometer (km)', '100');
      await _press(tester, 'Tambah kendaraan terlebih dahulu');
      await _field(tester, 'Nomor Plat Kendaraan', 'KT 1234 AB');
      await _press(tester, 'Simpan Kendaraan');
      await _press(tester, 'Simpan Pengisian');
      expect(logs.lastInput!.stationId, 'osm-way-573408974');
      expect(logs.lastInput!.stationName, 'SPBU Pertamina MT Haryono');
      expect(logs.lastInput!.liters, '2,5');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        ConstrainedBox(
          constraints: const BoxConstraints.tightFor(width: 0, height: 0),
        ),
      );
      router.dispose();
    },
  );
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:q_fuel/core/router/app_router.dart';
import 'package:q_fuel/core/theme/app_theme.dart';
import 'package:q_fuel/core/widgets/qfuel_text_field.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log_repository.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log_validation.dart';
import 'package:q_fuel/features/fuel_log/presentation/cubit/fuel_log_form_cubit.dart';
import 'package:q_fuel/features/vehicle/data/vehicle_repository.dart';
import 'fuel_log_test_support.dart';

Future<void> field(WidgetTester tester, String label, String value) async {
  final finder = find.descendant(
    of: find.widgetWithText(QFuelTextField, label),
    matching: find.byType(TextFormField),
  );
  await tester.ensureVisible(finder);
  await tester.enterText(finder, value);
}

Future<void> press(WidgetTester tester, String label) async {
  final target = find.text(label);
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> app(
  WidgetTester tester,
  GoRouter router,
  TestFuelLogs logs,
  TestVehicles vehicles,
) async {
  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<FuelLogRepository>.value(value: logs),
        RepositoryProvider<VehicleRepository>.value(value: vehicles),
      ],
      child: MaterialApp.router(
        theme: AppTheme.lightTheme,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test(
    'simpan ganda diblokir, gagal dapat dicoba kembali tanpa sukses palsu',
    () async {
      final logs = TestFuelLogs();
      final vehicles = TestVehicles();
      final pending = Completer<void>();
      logs.pending = pending.future;
      logs.fail = true;
      final cubit = FuelLogFormCubit(logs, vehicles);
      const input = FuelLogInput(
        vehicleId: 1,
        filledOn: '2026-11-10',
        odometer: '100',
        liters: '1',
        cost: '10000',
      );
      final first = cubit.save(input);
      await cubit.save(input);
      expect(logs.saves, 1);
      expect(cubit.state.saving, isTrue);
      pending.complete();
      await first;
      expect(cubit.state.saved, isFalse);
      expect(cubit.state.error, contains('ditolak'));
      logs.fail = false;
      await cubit.save(input);
      expect(cubit.state.saved, isTrue);
      await cubit.save(input);
      expect(logs.saves, 2);
      await cubit.close();
    },
  );

  testWidgets(
    'form menjaga input saat tambah kendaraan lalu menyimpan ke riwayat',
    (tester) async {
      final logs = TestFuelLogs();
      final vehicles = TestVehicles();
      final router = AppRouter.createRouter(initialLocation: '/fuel-logs');
      await app(tester, router, logs, vehicles);
      await press(tester, 'Catat Pengisian');
      await field(tester, 'Odometer (km)', '123');
      await field(tester, 'Liter', '3,5');
      await field(tester, 'Pembayaran (Rp)', '35.000');
      await field(tester, 'Nama SPBU (opsional)', 'SPBU Mandiri');
      await press(tester, 'Tambah kendaraan terlebih dahulu');
      await field(tester, 'Nomor Plat Kendaraan', 'KT 1234 AB');
      await press(tester, 'Simpan Kendaraan');
      expect(find.text('Catat Pengisian'), findsOneWidget);
      expect(find.text('3,5'), findsOneWidget);
      expect(find.text('SPBU Mandiri'), findsOneWidget);
      await press(tester, 'Simpan Pengisian');
      expect(logs.saves, 1);
      expect(logs.lastInput!.vehicleId, 1);
      expect(logs.lastInput!.stationName, 'SPBU Mandiri');
      expect(find.text('Pengisian: 1 kali'), findsOneWidget);
      expect(find.textContaining('35.000'), findsWidgets);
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
    'ubah, filter bulan, pembatalan dan konfirmasi hapus memperbarui ringkasan',
    (tester) async {
      final logs = TestFuelLogs();
      final vehicles = TestVehicles();
      await vehicles.save(plateNumber: 'KT 1234 AB', vehicleType: 'car');
      await logs.save(
        FuelLogInput(
          vehicleId: 1,
          filledOn: FuelLogValidation.dateText(DateTime.now()),
          odometer: '100',
          liters: '1',
          cost: '10000',
        ),
      );
      final router = AppRouter.createRouter(initialLocation: '/fuel-logs');
      await app(tester, router, logs, vehicles);
      await press(tester, 'Ubah');
      await field(tester, 'Pembayaran (Rp)', '20000');
      logs.fail = true;
      await press(tester, 'Simpan Pengisian');
      expect(find.text('Penyimpanan ditolak untuk pengujian'), findsOneWidget);
      expect(find.text('20000'), findsOneWidget);
      logs.fail = false;
      await press(tester, 'Simpan Pengisian');
      expect(find.textContaining('20.000'), findsWidgets);
      expect(logs.items.single.id, 1);
      await tester.tap(find.byTooltip('Bulan sebelumnya'));
      await tester.pumpAndSettle();
      expect(find.text('Pengisian: 0 kali'), findsOneWidget);
      await tester.tap(find.byTooltip('Bulan berikutnya'));
      await tester.pumpAndSettle();
      expect(find.text('Pengisian: 1 kali'), findsOneWidget);
      await press(tester, 'Hapus');
      await press(tester, 'Batal');
      expect(logs.deletes, 0);
      await press(tester, 'Hapus');
      await tester.tap(find.widgetWithText(TextButton, 'Hapus').last);
      await tester.pumpAndSettle();
      expect(logs.deletes, 1);
      expect(find.text('Pengisian: 0 kali'), findsOneWidget);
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

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:q_fuel/core/database/app_database.dart';
import 'package:q_fuel/core/router/app_router.dart';
import 'package:q_fuel/core/theme/app_theme.dart';
import 'package:q_fuel/features/vehicle/data/vehicle.dart';
import 'package:q_fuel/features/vehicle/data/vehicle_repository.dart';
import 'package:q_fuel/features/vehicle/presentation/cubit/vehicle_form_cubit.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _ControlledRepository extends VehicleRepository {
  _ControlledRepository() : super(AppDatabase(factory: databaseFactoryFfi));
  final pending = Completer<void>();
  int calls = 0;
  bool fail = false;
  bool saved = false;
  int deleteCalls = 0;
  bool hasLogs = false;

  @override
  Future<void> delete(int id) async {
    deleteCalls++;
    if (hasLogs) {
      throw const VehicleException(
        'Hapus catatan pengisiannya terlebih dahulu.',
      );
    }
    saved = false;
  }

  @override
  Future<List<Vehicle>> list() async => saved
      ? [
          const Vehicle(
            id: 1,
            plateNumber: 'KT 1234 AB',
            vehicleType: 'car',
            nickname: 'Harian',
            createdAt: '2026-11-23T00:00:00Z',
            updatedAt: '2026-11-23T00:00:00Z',
          ),
        ]
      : [];

  @override
  Future<void> save({
    int? id,
    required String plateNumber,
    required String vehicleType,
    String? nickname,
  }) async {
    calls++;
    await pending.future;
    if (fail) throw const VehicleException('Plat nomor sudah terdaftar');
    saved = true;
  }
}

void main() {
  testWidgets('hapus memerlukan konfirmasi dan memuat ulang daftar', (
    tester,
  ) async {
    final repository = _ControlledRepository()..saved = true;
    final router = AppRouter.createRouter(initialLocation: '/vehicles');
    await tester.pumpWidget(
      RepositoryProvider<VehicleRepository>.value(
        value: repository,
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hapus Kendaraan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(repository.deleteCalls, 0);
    expect(find.text('KT 1234 AB'), findsOneWidget);
    await tester.tap(find.byTooltip('Hapus Kendaraan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(repository.deleteCalls, 1);
    expect(find.text('Belum Ada Kendaraan'), findsOneWidget);
    await tester.pumpWidget(
      ConstrainedBox(
        constraints: const BoxConstraints.tightFor(width: 0, height: 0),
      ),
    );
    router.dispose();
  });

  testWidgets(
    'penolakan hapus dengan catatan menampilkan petunjuk dan menjaga daftar',
    (tester) async {
      final repository = _ControlledRepository()
        ..saved = true
        ..hasLogs = true;
      final router = AppRouter.createRouter(initialLocation: '/vehicles');
      await tester.pumpWidget(
        RepositoryProvider<VehicleRepository>.value(
          value: repository,
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Hapus Kendaraan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(
        find.text('Hapus catatan pengisiannya terlebih dahulu.'),
        findsOneWidget,
      );
      expect(find.text('KT 1234 AB'), findsOneWidget);
      await tester.pumpWidget(
        ConstrainedBox(
          constraints: const BoxConstraints.tightFor(width: 0, height: 0),
        ),
      );
      router.dispose();
    },
  );

  test('Cubit menolak simpan ganda selama operasi berlangsung', () async {
    final repository = _ControlledRepository();
    final cubit = VehicleFormCubit(repository);
    final first = cubit.save(plateNumber: 'KT 1234 AB', vehicleType: 'car');
    await cubit.save(plateNumber: 'KT 1234 AB', vehicleType: 'car');
    expect(cubit.state.saving, isTrue);
    expect(repository.calls, 1);
    repository.pending.complete();
    await first;
    expect(cubit.state.saved, isTrue);
    await cubit.close();
  });

  Future<GoRouter> openForm(
    WidgetTester tester,
    _ControlledRepository repository,
  ) async {
    final router = AppRouter.createRouter(initialLocation: '/vehicles');
    await tester.pumpWidget(
      RepositoryProvider<VehicleRepository>.value(
        value: repository,
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Belum Ada Kendaraan'), findsOneWidget);
    await tester.tap(find.byTooltip('Tambah Kendaraan'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'KT 1234 AB');
    await tester.enterText(find.byType(TextFormField).at(1), 'Harian');
    return router;
  }

  testWidgets(
    'simpan berhasil menutup form dan memuat ulang daftar dari repository',
    (tester) async {
      final repository = _ControlledRepository();
      final router = await openForm(tester, repository);
      await tester.tap(find.text('Simpan Kendaraan'));
      await tester.pump();
      repository.pending.complete();
      await tester.pumpAndSettle();
      expect(find.text('Tambah Kendaraan Baru'), findsNothing);
      expect(find.text('KT 1234 AB'), findsOneWidget);
      expect(find.text('Harian'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        ConstrainedBox(
          constraints: const BoxConstraints.tightFor(width: 0, height: 0),
        ),
      );
      router.dispose();
    },
  );

  testWidgets('gagal simpan mempertahankan input dan menampilkan pesan', (
    tester,
  ) async {
    final repository = _ControlledRepository()..fail = true;
    final router = await openForm(tester, repository);
    await tester.tap(find.text('Simpan Kendaraan'));
    await tester.pump();
    repository.pending.complete();
    await tester.pumpAndSettle();
    expect(find.text('Plat nomor sudah terdaftar'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).at(0))
          .controller!
          .text,
      'KT 1234 AB',
    );
    expect(find.text('Harian'), findsOneWidget);
    expect(repository.saved, isFalse);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(
      ConstrainedBox(
        constraints: const BoxConstraints.tightFor(width: 0, height: 0),
      ),
    );
    router.dispose();
  });
}

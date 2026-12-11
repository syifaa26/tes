import 'dart:convert';
import 'dart:async';
import 'package:q_fuel/core/database/app_database.dart';
import 'package:q_fuel/features/vehicle/data/vehicle.dart';
import 'package:q_fuel/features/vehicle/data/vehicle_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:q_fuel/core/services/location_service.dart';
import 'package:q_fuel/core/services/station_actions.dart';
import 'package:q_fuel/features/fuel_log/presentation/cubit/fuel_log_cubit.dart';
import 'package:q_fuel/features/station/presentation/cubit/station_cubit.dart';
import 'package:q_fuel/features/vehicle/presentation/cubit/vehicle_cubit.dart';
import 'backup_test_support.dart';

class _DelayedVehicles extends VehicleRepository {
  _DelayedVehicles() : super(AppDatabase(factory: databaseFactoryFfi));
  final events = StreamController<void>.broadcast();
  final requests = <Completer<List<Vehicle>>>[];
  Future<void> dispose() => events.close();
  @override
  Stream<void> get changes => events.stream;
  @override
  Future<List<Vehicle>> list() {
    final request = Completer<List<Vehicle>>();
    requests.add(request);
    return request.future;
  }
}

void main() {
  test(
    'pemuatan kendaraan sebelum impor tidak menimpa hasil pembaruan data',
    () async {
      final repository = _DelayedVehicles();
      final cubit = VehicleCubit(repository);
      final old = cubit.load();
      repository.events.add(null);
      await Future<void>.delayed(Duration.zero);
      final updated = cubit.stream.firstWhere(
        (state) => state.status == VehicleStatus.loaded,
      );
      repository.requests.last.complete([]);
      await updated;
      repository.requests.first.complete([
        const Vehicle(
          id: 1,
          plateNumber: 'KT 1234 AB',
          vehicleType: 'car',
          createdAt: '2026-11-10T00:00:00Z',
          updatedAt: '2026-11-10T00:00:00Z',
        ),
      ]);
      await old;
      expect(cubit.state.vehicles, isEmpty);
      await cubit.close();
      await repository.dispose();
    },
  );
  test(
    'impor/hapus memperbarui tab yang tersimpan dan menghapus filter kendaraan yang hilang',
    () async {
      final fixture = BackupFixture();
      await fixture.open();
      final vehicles = VehicleCubit(fixture.vehicles);
      final logs = FuelLogCubit(fixture.logs, fixture.vehicles);
      final stations = StationCubit(
        fixture.stations,
        LocationService(),
        StationActions(launch: (_) async => false),
      );
      try {
        await vehicles.load();
        await logs.load(
          month: DateTime(2026, 11),
          vehicleId: 1,
          changeVehicle: true,
        );
        await stations.load();
        final data = await fixture.data();
        (data['vehicles'] as List).single['id'] = 99;
        (data['vehicles'] as List).single['plate_number'] = 'B 9876 XY';
        (data['fuel_logs'] as List).single['vehicle_id'] = 99;
        final preview = await fixture.backup.preview(jsonEncode(data));
        final updatedVehicles = vehicles.stream.firstWhere(
          (s) => s.vehicles.any((v) => v.id == 99),
        );
        final updatedLogs = logs.stream.firstWhere(
          (s) =>
              !s.loading &&
              s.vehicleId == null &&
              s.page.logs.any((v) => v.vehicleId == 99),
        );
        await fixture.backup.restore(preview);
        await updatedVehicles.timeout(const Duration(seconds: 10));
        await updatedLogs.timeout(const Duration(seconds: 10));
        final clearedVehicles = vehicles.stream.firstWhere(
          (s) => s.status == VehicleStatus.loaded && s.vehicles.isEmpty,
        );
        final clearedLogs = logs.stream.firstWhere(
          (s) => !s.loading && s.page.count == 0,
        );
        final clearedFavorites = stations.stream.firstWhere(
          (s) =>
              !s.loading &&
              s.stations.isNotEmpty &&
              s.stations.every((v) => !v.favorite),
        );
        await fixture.backup.clearPersonal();
        await Future.wait([
          clearedVehicles,
          clearedLogs,
          clearedFavorites,
        ]).timeout(const Duration(seconds: 10));
        expect(stations.state.stations.length, 2);
      } finally {
        await vehicles.close();
        await logs.close();
        await stations.close();
        await fixture.close();
      }
    },
  );
}

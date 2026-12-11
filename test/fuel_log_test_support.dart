import 'package:q_fuel/core/database/app_database.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log_repository.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log_validation.dart';
import 'package:q_fuel/features/vehicle/data/vehicle.dart';
import 'package:q_fuel/features/vehicle/data/vehicle_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class TestVehicles extends VehicleRepository {
  TestVehicles() : super(AppDatabase(factory: databaseFactoryFfi));
  List<Vehicle> items = [];
  @override
  Future<List<Vehicle>> list() async => items;
  @override
  Future<void> save({
    int? id,
    required String plateNumber,
    required String vehicleType,
    String? nickname,
  }) async {
    items = [
      Vehicle(
        id: 1,
        plateNumber: plateNumber,
        vehicleType: vehicleType,
        createdAt: '2026-01-01T00:00:00Z',
        updatedAt: '2026-01-01T00:00:00Z',
      ),
    ];
  }
}

class TestFuelLogs extends FuelLogRepository {
  TestFuelLogs() : super(AppDatabase(factory: databaseFactoryFfi));
  List<FuelLog> items = [];
  int saves = 0, deletes = 0;
  FuelLogInput? lastInput;
  Future<void>? pending;
  bool fail = false;
  @override
  Future<List<FuelStationOption>> stations() async => const [];
  @override
  Future<FuelLogPage> list(DateTime month, {int? vehicleId}) async {
    final rows = items.where((log) {
      final date = DateTime.parse(log.filledOn);
      return date.year == month.year &&
          date.month == month.month &&
          (vehicleId == null || log.vehicleId == vehicleId);
    }).toList();
    return FuelLogPage(
      rows,
      rows.fold(0, (sum, log) => sum + log.totalCostRupiah),
      rows.fold(0, (sum, log) => sum + log.liters),
      rows.length,
    );
  }

  @override
  Future<void> save(FuelLogInput input, {int? id}) async {
    saves++;
    lastInput = input;
    if (pending != null) await pending;
    if (fail) {
      throw const FuelLogException('Penyimpanan ditolak untuk pengujian');
    }
    final log = FuelLog(
      id: id ?? saves,
      vehicleId: input.vehicleId,
      filledOn: input.filledOn,
      odometerKm: int.parse(input.odometer),
      liters: FuelLogValidation.liters(input.liters),
      totalCostRupiah: FuelLogValidation.integer(input.cost, 'Biaya'),
      createdAt: '2026-01-01T00:00:00Z',
      plateNumber: 'KT 1234 AB',
      stationName: input.stationName,
      notes: input.notes,
    );
    items = [...items.where((item) => item.id != log.id), log];
  }

  @override
  Future<void> delete(int id) async {
    deletes++;
    items = items.where((log) => log.id != id).toList();
  }
}

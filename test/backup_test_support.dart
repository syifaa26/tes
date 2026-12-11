import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:q_fuel/core/database/app_database.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log_repository.dart';
import 'package:q_fuel/features/settings/data/backup_codec.dart';
import 'package:q_fuel/features/settings/data/backup_repository.dart';
import 'package:q_fuel/features/station/data/station_catalog.dart';
import 'package:q_fuel/features/station/data/station_repository.dart';
import 'package:q_fuel/features/vehicle/data/vehicle_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class BackupFixture {
  late Directory directory;
  late AppDatabase store;
  late VehicleRepository vehicles;
  late FuelLogRepository logs;
  late StationRepository stations;
  late BackupRepository backup;
  Future<void> open() async {
    sqfliteFfiInit();
    directory = await Directory.systemTemp.createTemp('qfuel_backup_');
    store = AppDatabase(
      factory: databaseFactoryFfi,
      path: p.join(directory.path, 'qfuel.db'),
    );
    vehicles = VehicleRepository(store);
    logs = FuelLogRepository(store, now: () => DateTime(2026, 11, 23));
    stations = StationRepository(
      store,
      catalog: StationCatalog(
        load: () => File('assets/data/stations.json').readAsString(),
      ),
    );
    backup = BackupRepository(
      store,
      prepareStations: stations.initialize,
      codec: BackupCodec(now: () => DateTime(2026, 11, 23)),
    );
    await stations.initialize();
    await vehicles.save(
      plateNumber: 'KT 1234 AB',
      vehicleType: 'car',
      nickname: 'Kendaraan uji',
    );
    final car = (await vehicles.list()).single;
    await logs.save(
      FuelLogInput(
        vehicleId: car.id,
        filledOn: '2026-11-10',
        odometer: '100',
        liters: '2,123456789',
        cost: '25000',
        stationId: 'osm-way-573408974',
        notes: 'Catatan uji',
      ),
    );
    await stations.setFavorite('osm-way-573408974', true);
  }

  Future<Map<String, dynamic>> data() async =>
      jsonDecode(await backup.exportJson()) as Map<String, dynamic>;
  Future<void> close() async {
    await stations.close();
    await store.dispose();
    await directory.delete(recursive: true);
  }
}

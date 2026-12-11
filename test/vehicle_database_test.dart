import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:q_fuel/core/database/app_database.dart';
import 'package:q_fuel/features/vehicle/data/vehicle_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  late Directory directory;
  late AppDatabase store;
  late VehicleRepository repository;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('qfuel_test_');
    store = AppDatabase(
      factory: databaseFactoryFfi,
      path: p.join(directory.path, 'qfuel.db'),
    );
    repository = VehicleRepository(store);
  });
  tearDown(() async {
    await store.close();
    await directory.delete(recursive: true);
  });

  test('database baru kosong, empat tabel, FK dan dua indeks aktif', () async {
    final db = await store.database;
    expect(await repository.list(), isEmpty);
    for (final table in [
      'vehicles',
      'stations',
      'fuel_logs',
      'station_favorites',
    ]) {
      expect(await db.query(table), isEmpty);
    }
    expect((await db.rawQuery('PRAGMA foreign_keys')).single.values.single, 1);
    expect((await db.rawQuery('PRAGMA user_version')).single.values.single, 1);
    final indexes = await db.rawQuery("PRAGMA index_list('fuel_logs')");
    expect(
      indexes.map((row) => row['name']),
      containsAll(['fuel_logs_vehicle_date', 'fuel_logs_date']),
    );
  });

  test(
    'CRUD normalisasi, plat unik, identitas edit dan persistensi reopen',
    () async {
      await repository.save(
        plateNumber: '  kt   1234   ab  ',
        vehicleType: 'car',
        nickname: ' Harian ',
      );
      final original = (await repository.list()).single;
      expect(original.plateNumber, 'KT 1234 AB');
      expect(original.nickname, 'Harian');
      expect(DateTime.parse(original.createdAt).isUtc, isTrue);
      await expectLater(
        repository.save(plateNumber: 'kt 1234 ab', vehicleType: 'car'),
        throwsA(isA<VehicleException>()),
      );
      await repository.save(
        id: original.id,
        plateNumber: 'B 999 Z',
        vehicleType: 'motorcycle',
      );
      await store.close();
      final updated = (await repository.list()).single;
      expect(updated.id, original.id);
      expect(updated.createdAt, original.createdAt);
      expect(updated.plateNumber, 'B 999 Z');
      expect(updated.vehicleType, 'motorcycle');
      expect(updated.nickname, isNull);
      await repository.delete(updated.id);
      await store.close();
      expect(await repository.list(), isEmpty);
    },
  );

  test(
    'validasi plat/tipe, duplikat saat edit dan ID hilang tidak mengubah data',
    () async {
      for (final plate in ['', 'ABC 1234 Z', 'B 12345 AB', 'B 12']) {
        await expectLater(
          repository.save(plateNumber: plate, vehicleType: 'car'),
          throwsA(isA<VehicleException>()),
        );
      }
      await expectLater(
        repository.save(plateNumber: 'B 12 AB', vehicleType: 'truck'),
        throwsA(isA<VehicleException>()),
      );
      await repository.save(plateNumber: 'B 1 A', vehicleType: 'car');
      await repository.save(plateNumber: 'B 2 A', vehicleType: 'motorcycle');
      final vehicles = await repository.list();
      await expectLater(
        repository.save(
          id: vehicles.last.id,
          plateNumber: 'B 1 A',
          vehicleType: 'car',
        ),
        throwsA(isA<VehicleException>()),
      );
      await expectLater(
        repository.save(id: 999, plateNumber: 'B 3 A', vehicleType: 'car'),
        throwsA(isA<VehicleException>()),
      );
      expect((await repository.list()).map((v) => v.plateNumber), [
        'B 1 A',
        'B 2 A',
      ]);
    },
  );

  test(
    'FK restrict kendaraan, set null SPBU, cascade favorit dan rollback',
    () async {
      final db = await store.database;
      await repository.save(plateNumber: 'KT 1 A', vehicleType: 'car');
      final id = (await repository.list()).single.id;
      await db.insert('stations', {
        'id': 'test',
        'name': 'Fixture',
        'address': 'Alamat uji',
        'city': 'Uji',
        'latitude': 0,
        'longitude': 0,
        'source': 'fixture test',
        'verified_at': '2026-11-23',
      });
      await db.insert('station_favorites', {
        'station_id': 'test',
        'created_at': '2026-11-23T00:00:00Z',
      });
      final log = <String, Object?>{
        'vehicle_id': id,
        'station_id': 'test',
        'station_name': 'Salinan',
        'filled_on': '2026-11-23',
        'odometer_km': 0,
        'liters': 1.25,
        'total_cost_rupiah': 15000,
        'created_at': '2026-11-23T00:00:00Z',
        'updated_at': '2026-11-23T00:00:00Z',
      };
      await db.insert('fuel_logs', log);
      await expectLater(
        repository.delete(id),
        throwsA(
          isA<VehicleException>().having(
            (e) => e.message,
            'message',
            contains('Hapus catatan'),
          ),
        ),
      );
      await expectLater(
        db.delete('vehicles', where: 'id = ?', whereArgs: [id]),
        throwsA(isA<DatabaseException>()),
      );
      await db.delete('stations');
      expect((await db.query('fuel_logs')).single['station_id'], isNull);
      expect((await db.query('fuel_logs')).single['station_name'], 'Salinan');
      expect(await db.query('station_favorites'), isEmpty);
      await expectLater(
        db.transaction((txn) async {
          await txn.delete('fuel_logs');
          await txn.insert('fuel_logs', {
            ...log,
            'station_id': null,
            'vehicle_id': 999,
          });
        }),
        throwsA(isA<DatabaseException>()),
      );
      expect(await db.query('fuel_logs'), hasLength(1));
      expect(await db.rawQuery('PRAGMA foreign_key_check'), isEmpty);
      expect(
        (await db.rawQuery('PRAGMA integrity_check')).single.values.single,
        'ok',
      );
    },
  );

  test(
    'CHECK menolak angka, koordinat dan tipe kendaraan tidak valid',
    () async {
      final db = await store.database;
      await repository.save(plateNumber: 'B 1 A', vehicleType: 'car');
      final id = (await repository.list()).single.id;
      final log = <String, Object?>{
        'vehicle_id': id,
        'filled_on': '2026-11-23',
        'odometer_km': 0,
        'liters': 1.5,
        'total_cost_rupiah': 15000,
        'created_at': '2026-11-23T00:00:00Z',
        'updated_at': '2026-11-23T00:00:00Z',
      };
      for (final invalid in <Map<String, Object?>>[
        {'odometer_km': -1},
        {'odometer_km': 0.5},
        {'liters': 0},
        {'liters': double.infinity},
        {'total_cost_rupiah': -1},
        {'total_cost_rupiah': 0.5},
      ]) {
        await expectLater(
          db.insert('fuel_logs', {...log, ...invalid}),
          throwsA(isA<DatabaseException>()),
        );
      }
      await expectLater(
        db.insert('stations', {
          'id': 'bad',
          'name': 'Fixture',
          'address': 'Uji',
          'city': 'Uji',
          'latitude': 91,
          'longitude': 0,
          'source': 'test',
          'verified_at': '2026-11-23',
        }),
        throwsA(isA<DatabaseException>()),
      );
      await expectLater(
        db.update('vehicles', {'vehicle_type': 'truck'}),
        throwsA(isA<DatabaseException>()),
      );
      expect(await db.query('fuel_logs'), isEmpty);
    },
  );
}

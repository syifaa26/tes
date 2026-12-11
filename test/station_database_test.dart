import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:q_fuel/core/database/app_database.dart';
import 'package:q_fuel/features/station/data/station_catalog.dart';
import 'package:q_fuel/features/station/data/station_repository.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log_repository.dart';
import 'package:q_fuel/features/vehicle/data/vehicle_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'station_test_support.dart';

void main() {
  sqfliteFfiInit();
  late Directory directory;
  late AppDatabase store;
  late StationCatalog catalog;
  late StationRepository repository;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('qfuel_station_');
    store = AppDatabase(
      factory: databaseFactoryFfi,
      path: p.join(directory.path, 'qfuel.db'),
    );
    catalog = StationCatalog(load: () async => catalogJson());
    repository = StationRepository(store, catalog: catalog);
  });
  tearDown(() async {
    await repository.close();
    await store.close();
    await directory.delete(recursive: true);
  });

  test(
    'katalog aktual valid, seed berulang tidak menghapus favorit/catatan/identitas',
    () async {
      final rows = await repository.list();
      expect(rows.length, 2);
      expect(
        rows.every(
          (s) => s.city == 'Balikpapan' && s.source.startsWith('https://'),
        ),
        isTrue,
      );
      await repository.setFavorite(rows.first.id, true);
      final vehicles = VehicleRepository(store);
      await vehicles.save(plateNumber: 'KT 1234 AB', vehicleType: 'car');
      final car = (await vehicles.list()).single;
      final logs = FuelLogRepository(store, now: () => DateTime(2026, 11, 23));
      await logs.save(
        FuelLogInput(
          vehicleId: car.id,
          filledOn: '2026-11-10',
          odometer: '0',
          liters: '1',
          cost: '10000',
          stationId: rows.first.id,
        ),
      );
      await catalog.seed(await store.database);
      await catalog.seed(await store.database);
      await store.close();
      final reopened = await repository.list();
      expect(reopened.length, 2);
      expect(reopened.first.favorite, isTrue);
      expect(
        (await logs.list(DateTime(2026, 11))).logs.single.stationId,
        rows.first.id,
      );
      await repository.setFavorite(rows.first.id, false);
      expect((await repository.list()).first.favorite, isFalse);
    },
  );

  test(
    'versi/koordinat/ID ganda/metadata invalid menolak seluruh katalog tanpa mengubah data lama',
    () async {
      final original = await repository.list();
      await repository.setFavorite(original.first.id, true);
      for (final change in <void Function(Map<String, dynamic>)>[
        (data) => data['schema_version'] = 2,
        (data) => (data['stations'] as List).last['latitude'] = 91,
        (data) => (data['stations'] as List).last['id'] =
            (data['stations'] as List).first['id'],
        (data) => (data['stations'] as List).last['verified_at'] = '2026-02-30',
        (data) => (data['stations'] as List).last['name'] = '',
      ]) {
        final data = jsonDecode(catalogJson()) as Map<String, dynamic>;
        (data['stations'] as List).first['name'] = 'Tidak boleh diterapkan';
        change(data);
        await expectLater(
          StationCatalog(
            load: () async => jsonEncode(data),
          ).seed(await store.database),
          throwsA(isA<FormatException>()),
        );
        expect((await repository.list()).first.name, original.first.name);
        expect((await repository.list()).first.favorite, isTrue);
      }
    },
  );

  test(
    'pembaruan katalog memakai update dan mempertahankan FK, favorit serta salinan nama',
    () async {
      final first = (await repository.list()).first;
      await repository.setFavorite(first.id, true);
      final data = jsonDecode(catalogJson()) as Map<String, dynamic>;
      for (final row in data['stations'] as List) {
        if (row['id'] == first.id) row['address'] = 'Alamat diperbarui';
      }
      await StationCatalog(
        load: () async => jsonEncode(data),
      ).seed(await store.database);
      final after = (await repository.list()).firstWhere(
        (s) => s.id == first.id,
      );
      expect(after.address, 'Alamat diperbarui');
      expect(after.favorite, isTrue);
      await expectLater(
        repository.setFavorite('tidak-ada', true),
        throwsStateError,
      );
    },
  );
}

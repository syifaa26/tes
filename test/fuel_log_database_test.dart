import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:q_fuel/core/database/app_database.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log_repository.dart';
import 'package:q_fuel/features/vehicle/data/vehicle_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  late Directory directory;
  late AppDatabase store;
  late FuelLogRepository logs;
  late VehicleRepository vehicles;
  late int car, motorcycle;
  final month = DateTime(2026, 11);
  FuelLogInput input({
    int? vehicle,
    String date = '2026-11-10',
    String odo = '100',
    String liters = '3,5',
    String cost = '35.000',
  }) => FuelLogInput(
    vehicleId: vehicle ?? car,
    filledOn: date,
    odometer: odo,
    liters: liters,
    cost: cost,
    stationName: ' SPBU Pribadi ',
    fuelType: 'Pertamax',
    notes: ' Harian ',
  );

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('qfuel_fuel_');
    store = AppDatabase(
      factory: databaseFactoryFfi,
      path: p.join(directory.path, 'qfuel.db'),
    );
    logs = FuelLogRepository(store, now: () => DateTime(2026, 11, 23));
    vehicles = VehicleRepository(store);
    await vehicles.save(plateNumber: 'KT 1234 AB', vehicleType: 'car');
    await vehicles.save(plateNumber: 'KT 5678 AB', vehicleType: 'motorcycle');
    final all = await vehicles.list();
    car = all.first.id;
    motorcycle = all.last.id;
  });
  tearDown(() async {
    await store.close();
    await directory.delete(recursive: true);
  });

  test(
    'CRUD, presisi, tanggal audit UTC dan persistensi pembukaan ulang',
    () async {
      final empty = await logs.list(month);
      expect([empty.count, empty.cost, empty.liters], [0, 0, 0]);
      await logs.save(input(liters: '3,123456789'));
      final original = (await logs.list(month)).logs.single;
      expect(original.liters, 3.123456789);
      expect(original.totalCostRupiah, 35000);
      expect(original.stationName, 'SPBU Pribadi');
      expect(original.notes, 'Harian');
      expect(DateTime.parse(original.createdAt).isUtc, isTrue);
      await logs.save(
        input(odo: '101', cost: '40000'),
        id: original.id,
      );
      await store.close();
      final after = (await logs.list(month)).logs.single;
      expect(after.id, original.id);
      expect(after.createdAt, original.createdAt);
      expect(after.odometerKm, 101);
      await expectLater(vehicles.delete(car), throwsA(isA<VehicleException>()));
      await logs.delete(after.id);
      expect((await logs.list(month)).count, 0);
      await vehicles.delete(car);
    },
  );

  test(
    'filter daftar dan agregasi sama, tanggal pengisian menentukan bulan',
    () async {
      await logs.save(input(date: '2026-10-31', odo: '0'));
      await logs.save(input(date: '2026-11-01', odo: '100'));
      await logs.save(
        input(date: '2026-11-23', odo: '200', cost: '45000', liters: '4,5'),
      );
      await logs.save(
        input(vehicle: motorcycle, odo: '1', cost: '10000', liters: '1'),
      );
      final all = await logs.list(month);
      expect(all.count, 3);
      expect(all.cost, 90000);
      expect(all.liters, 9);
      expect(all.logs.first.filledOn, '2026-11-23');
      final onlyCar = await logs.list(month, vehicleId: car);
      expect(onlyCar.count, 2);
      expect(onlyCar.cost, 80000);
      expect(onlyCar.liters, 8);
      expect(onlyCar.logs.every((log) => log.vehicleId == car), isTrue);
      expect((await logs.list(DateTime(2026, 10))).count, 1);
    },
  );

  test(
    'validasi tanggal, kendaraan wajib dan perubahan gagal tidak menulis data',
    () async {
      for (final date in [
        '2026-02-30',
        '2026-13-01',
        '2026-11-24',
        '2026-1-01',
        '0000-01-01',
      ]) {
        await expectLater(
          logs.save(input(date: date)),
          throwsA(isA<FuelLogException>()),
        );
      }
      await expectLater(
        logs.save(input(vehicle: 999)),
        throwsA(isA<FuelLogException>()),
      );
      expect((await logs.list(month)).count, 0);
    },
  );

  test(
    'odometer sisipan sebelum/sesudah, nilai sama dan urutan hari sama',
    () async {
      await logs.save(input(date: '2026-11-01', odo: '100'));
      await logs.save(input(date: '2026-11-20', odo: '200'));
      await expectLater(
        logs.save(input(odo: '99')),
        throwsA(isA<FuelLogException>()),
      );
      await expectLater(
        logs.save(input(odo: '201')),
        throwsA(isA<FuelLogException>()),
      );
      await logs.save(input(odo: '150'));
      await logs.save(input(odo: '150'));
      await expectLater(
        logs.save(input(odo: '149')),
        throwsA(isA<FuelLogException>()),
      );
      final page = await logs.list(month);
      expect(page.count, 4);
      final tied = page.logs
          .where((log) => log.filledOn == '2026-11-10')
          .toList();
      expect(tied.first.id, greaterThan(tied.last.id));
    },
  );

  test(
    'edit tanggal/kendaraan mengecualikan diri dan rollback bila tidak berurutan',
    () async {
      await logs.save(input(odo: '100'));
      final original = (await logs.list(month)).logs.single;
      await logs.save(input(date: '2026-11-20', odo: '200'));
      await expectLater(
        logs.save(input(odo: '250'), id: original.id),
        throwsA(isA<FuelLogException>()),
      );
      await expectLater(
        logs.save(input(date: '2026-11-21'), id: original.id),
        throwsA(isA<FuelLogException>()),
      );
      expect((await logs.list(month)).logs.last.odometerKm, 100);
      await logs.save(input(vehicle: motorcycle, odo: '500'));
      await expectLater(
        logs.save(
          input(vehicle: motorcycle, date: '2026-11-11', odo: '100'),
          id: original.id,
        ),
        throwsA(isA<FuelLogException>()),
      );
      expect((await logs.list(month, vehicleId: car)).count, 2);
      await logs.save(
        input(vehicle: motorcycle, date: '2026-11-11', odo: '500'),
        id: original.id,
      );
      expect((await logs.list(month, vehicleId: car)).count, 1);
      expect((await logs.list(month, vehicleId: motorcycle)).count, 2);
    },
  );

  test(
    'pilihan katalog menyimpan nama, FK null mempertahankan salinan saat SPBU dihapus',
    () async {
      final db = await store.database;
      await db.insert('stations', {
        'id': 'fixture',
        'name': 'SPBU Uji',
        'address': 'Alamat uji',
        'city': 'Kota Uji',
        'latitude': 0,
        'longitude': 0,
        'source': 'fixture pengujian',
        'verified_at': '2026-11-01',
      });
      expect((await logs.stations()).single.id, 'fixture');
      await logs.save(
        FuelLogInput(
          vehicleId: car,
          filledOn: '2026-11-10',
          odometer: '0',
          liters: '1',
          cost: '1',
          stationId: 'fixture',
        ),
      );
      expect((await logs.list(month)).logs.single.stationName, 'SPBU Uji');
      await db.delete('stations', where: 'id = ?', whereArgs: ['fixture']);
      final after = (await logs.list(month)).logs.single;
      expect(after.stationId, isNull);
      expect(after.stationName, 'SPBU Uji');
    },
  );

  test('SPBU null/manual, FK dan kegagalan edit/hapus ID hilang', () async {
    await logs.save(
      FuelLogInput(
        vehicleId: car,
        filledOn: '2026-11-10',
        odometer: '0',
        liters: '1',
        cost: '1',
      ),
    );
    expect((await logs.list(month)).logs.single.stationName, isNull);
    await expectLater(
      logs.save(input(), id: 999),
      throwsA(isA<FuelLogException>()),
    );
    await expectLater(logs.delete(999), throwsA(isA<FuelLogException>()));
    await expectLater(
      logs.save(
        FuelLogInput(
          vehicleId: car,
          filledOn: '2026-11-10',
          odometer: '1',
          liters: '1',
          cost: '1',
          stationId: 'tidak-ada',
        ),
      ),
      throwsA(isA<FuelLogException>()),
    );
    expect((await logs.list(month)).count, 1);
  });
}

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_fuel/features/settings/data/backup_document.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'backup_test_support.dart';

void main() {
  late BackupFixture fixture;
  setUp(() async {
    fixture = BackupFixture();
    await fixture.open();
  });
  tearDown(() => fixture.close());

  test(
    'ekspor snapshot hanya data pribadi, format versi dan angka presisi tetap',
    () async {
      final data = await fixture.data();
      expect(data['format'], 'qfuel.backup');
      expect(data['version'], 1);
      expect(
        data.keys,
        unorderedEquals([
          'format',
          'version',
          'exported_at',
          'vehicles',
          'fuel_logs',
          'favorites',
        ]),
      );
      expect((data['fuel_logs'] as List).single['liters'], 2.123456789);
      expect(
        (data['fuel_logs'] as List).single['total_cost_rupiah'],
        isA<int>(),
      );
      expect(data.containsKey('stations'), isFalse);
      expect(data.containsKey('position'), isFalse);
      expect(DateTime.parse(data['exported_at'] as String).isUtc, isTrue);
    },
  );
  test(
    'pratinjau tidak menulis; penggantian mempertahankan ID/audit/presisi dan persisten',
    () async {
      final data = await fixture.data();
      final originalCreated = (data['vehicles'] as List).single['created_at'];
      (data['vehicles'] as List).single['id'] = 99;
      (data['vehicles'] as List).single['plate_number'] = ' b   9876   xy ';
      (data['fuel_logs'] as List).single['id'] = 77;
      (data['fuel_logs'] as List).single['vehicle_id'] = 99;
      final preview = await fixture.backup.preview(jsonEncode(data));
      expect(preview.document.counts.vehicles, 1);
      expect((await fixture.vehicles.list()).single.plateNumber, 'KT 1234 AB');
      await fixture.backup.restore(preview);
      await fixture.store.close();
      final car = (await fixture.vehicles.list()).single;
      expect(car.id, 99);
      expect(car.plateNumber, 'B 9876 XY');
      expect(car.createdAt, originalCreated);
      final log = (await fixture.logs.list(DateTime(2026, 11))).logs.single;
      expect(log.id, 77);
      expect(log.vehicleId, 99);
      expect(log.liters, 2.123456789);
      expect(
        (await fixture.stations.list())
            .firstWhere((s) => s.id == 'osm-way-573408974')
            .favorite,
        isTrue,
      );
    },
  );
  test(
    'SPBU asing dilepas dan nama dipertahankan, favorit asing dilewati dengan jumlah',
    () async {
      final data = await fixture.data();
      (data['fuel_logs'] as List).single['station_id'] = 'asing';
      (data['fuel_logs'] as List).single['station_name'] = 'Nama dari cadangan';
      (data['favorites'] as List).add({
        'station_id': 'asing',
        'created_at': '2026-11-10T00:00:00Z',
      });
      final preview = await fixture.backup.preview(jsonEncode(data));
      expect(preview.unknownStations, 1);
      expect(preview.unknownFavorites, 1);
      final applied = await fixture.backup.restore(preview);
      expect(applied.unknownFavorites, 1);
      final log = (await fixture.logs.list(DateTime(2026, 11))).logs.single;
      expect(log.stationId, isNull);
      expect(log.stationName, 'Nama dari cadangan');
      expect((await fixture.backup.counts()).favorites, 1);
      expect((await fixture.stations.list()).length, 2);
    },
  );
  test(
    'gagal INSERT setelah delete sementara menggulung balik seluruh data dan tidak memberi sinyal sukses',
    () async {
      final before = await fixture.data();
      final changed = await fixture.data();
      (changed['vehicles'] as List).single['plate_number'] = 'B 999 ZZ';
      final preview = await fixture.backup.preview(jsonEncode(changed));
      final db = await fixture.store.database;
      await db.execute(
        "CREATE TRIGGER stop_restore BEFORE INSERT ON fuel_logs BEGIN SELECT RAISE(ABORT, 'fixture'); END",
      );
      var events = 0;
      final subscription = fixture.store.changes.listen((_) => events++);
      await expectLater(
        fixture.backup.restore(preview),
        throwsA(isA<DatabaseException>()),
      );
      final after = await fixture.data();
      for (final key in ['vehicles', 'fuel_logs', 'favorites']) {
        expect(after[key], before[key]);
      }
      await Future<void>.delayed(Duration.zero);
      expect(events, 0);
      await subscription.cancel();
    },
  );
  test(
    'hapus data pribadi mempertahankan katalog dan kegagalan DELETE bersifat atomik',
    () async {
      final db = await fixture.store.database;
      await db.execute(
        "CREATE TRIGGER stop_delete BEFORE DELETE ON vehicles BEGIN SELECT RAISE(ABORT, 'fixture'); END",
      );
      await expectLater(
        fixture.backup.clearPersonal(),
        throwsA(isA<DatabaseException>()),
      );
      var counts = await fixture.backup.counts();
      expect([counts.vehicles, counts.logs, counts.favorites], [1, 1, 1]);
      await db.execute('DROP TRIGGER stop_delete');
      await fixture.backup.clearPersonal();
      counts = await fixture.backup.counts();
      expect([counts.vehicles, counts.logs, counts.favorites], [0, 0, 0]);
      expect((await fixture.stations.list()).length, 2);
    },
  );
  test(
    'cadangan kosong merupakan penggantian lengkap yang sah setelah konfirmasi',
    () async {
      final data = await fixture.data();
      data['vehicles'] = [];
      data['fuel_logs'] = [];
      data['favorites'] = [];
      final preview = await fixture.backup.preview(jsonEncode(data));
      expect((await fixture.backup.counts()).vehicles, 1);
      await fixture.backup.restore(preview);
      expect((await fixture.backup.counts()).vehicles, 0);
      expect((await fixture.stations.list()).length, 2);
    },
  );
  test(
    'validasi diulang saat konfirmasi agar dokumen tidak valid tidak melewati batas repository',
    () async {
      final preview = await fixture.backup.preview(
        await fixture.backup.exportJson(),
      );
      expect(
        () => preview.document.vehicles.first['id'] = 88,
        throwsUnsupportedError,
      );
      final forged = BackupPreview(
        BackupDocument(json: '{}', vehicles: [], logs: [], favorites: []),
        0,
        0,
      );
      await expectLater(
        fixture.backup.restore(forged),
        throwsA(isA<BackupException>()),
      );
      expect((await fixture.backup.counts()).vehicles, 1);
    },
  );
}

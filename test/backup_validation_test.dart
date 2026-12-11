import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_fuel/features/settings/data/backup_document.dart';
import 'backup_test_support.dart';

void main() {
  late BackupFixture fixture;
  setUp(() async {
    fixture = BackupFixture();
    await fixture.open();
  });
  tearDown(() => fixture.close());
  test(
    'versi/kolom/tipe/unik/relasi/angka/tanggal/audit invalid ditolak tanpa mengubah data',
    () async {
      final changes = <void Function(Map<String, dynamic>)>[
        (d) => d['version'] = 2,
        (d) => d['version'] = 1.0,
        (d) => d['position'] = {'latitude': 0},
        (d) => d['vehicles'] = 'salah',
        (d) => (d['vehicles'] as List).add(
          Map.of((d['vehicles'] as List).single as Map),
        ),
        (d) => (d['vehicles'] as List).add({
          ...Map.of((d['vehicles'] as List).single as Map),
          'id': 2,
          'plate_number': 'kt   1234 ab',
        }),
        (d) => (d['vehicles'] as List).single['id'] = 0,
        (d) => (d['vehicles'] as List).single['id'] = 9007199254740992,
        (d) => (d['vehicles'] as List).single['vehicle_type'] = 'truck',
        (d) => (d['vehicles'] as List).single['nickname'] = 123,
        (d) => (d['fuel_logs'] as List).single['vehicle_id'] = 999,
        (d) => (d['fuel_logs'] as List).single['total_cost_rupiah'] = 1.5,
        (d) => (d['fuel_logs'] as List).single['odometer_km'] = -1,
        (d) => (d['fuel_logs'] as List).single['liters'] = 'NaN',
        (d) => (d['fuel_logs'] as List).single['liters'] = 0,
        (d) => (d['fuel_logs'] as List).single['filled_on'] = '2026-02-30',
        (d) => (d['fuel_logs'] as List).single['filled_on'] = '2026-11-24',
        (d) => (d['fuel_logs'] as List).single['created_at'] =
            '2026-02-30T00:00:00Z',
        (d) => (d['fuel_logs'] as List).single['updated_at'] =
            '2020-01-01T00:00:00Z',
        (d) => (d['favorites'] as List).add(
          Map.of((d['favorites'] as List).single as Map),
        ),
      ];
      for (var i = 0; i < changes.length; i++) {
        final data = await fixture.data();
        changes[i](data);
        await expectLater(
          fixture.backup.preview(jsonEncode(data)),
          throwsA(isA<BackupException>()),
          reason: 'Kasus $i',
        );
        expect((await fixture.backup.counts()).logs, 1);
      }
      for (final json in [
        '{',
        '[]',
        'null',
        '{"format":"qfuel.backup","version":1,"exported_at":"2026-11-10T00:00:00Z","vehicles":[],"fuel_logs":[{"liters":1e999}],"favorites":[]}',
      ]) {
        await expectLater(
          fixture.backup.preview(json),
          throwsA(isA<BackupException>()),
        );
      }
    },
  );
  test(
    'odometer disusun menurut tanggal/created_at/ID, setara sah dan kendaraan terpisah',
    () async {
      final data = await fixture.data();
      final original = Map<String, dynamic>.from(
        (data['fuel_logs'] as List).single as Map,
      );
      (data['fuel_logs'] as List).insert(0, {
        ...original,
        'id': 2,
        'odometer_km': 99,
      });
      await expectLater(
        fixture.backup.preview(jsonEncode(data)),
        throwsA(isA<BackupException>()),
      );
      (data['fuel_logs'] as List).first['odometer_km'] = 100;
      expect(
        (await fixture.backup.preview(jsonEncode(data))).document.logs.length,
        2,
      );
      (data['fuel_logs'] as List).first['filled_on'] = '2026-11-09';
      (data['fuel_logs'] as List).first['odometer_km'] = 101;
      await expectLater(
        fixture.backup.preview(jsonEncode(data)),
        throwsA(isA<BackupException>()),
      );
      (data['vehicles'] as List).add({
        ...(data['vehicles'] as List).single as Map,
        'id': 2,
        'plate_number': 'B 9876 XY',
      });
      (data['fuel_logs'] as List).first['vehicle_id'] = 2;
      expect(
        (await fixture.backup.preview(
          jsonEncode(data),
        )).document.vehicles.length,
        2,
      );
    },
  );
}

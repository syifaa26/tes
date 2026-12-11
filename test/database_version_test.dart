import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:q_fuel/core/database/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  test(
    'versi lebih baru ditolak tanpa menghapus data, koneksi dapat dicoba lagi',
    () async {
      final directory = await Directory.systemTemp.createTemp('qfuel_version_');
      final path = p.join(directory.path, 'future.db');
      final store = AppDatabase(factory: databaseFactoryFfi, path: path);
      try {
        final future = await databaseFactoryFfi.openDatabase(
          path,
          options: OpenDatabaseOptions(
            version: 2,
            onCreate: (db, version) async {
              await db.execute('CREATE TABLE sentinel (value TEXT)');
              await db.insert('sentinel', {'value': 'tetap tersimpan'});
            },
          ),
        );
        await future.close();
        for (var attempt = 0; attempt < 2; attempt++) {
          await expectLater(store.database, throwsA(anything));
        }
        final preserved = await databaseFactoryFfi.openDatabase(path);
        expect(await preserved.getVersion(), 2);
        expect(
          (await preserved.query('sentinel')).single['value'],
          'tetap tersimpan',
        );
        await preserved.close();
      } finally {
        await store.close();
        await directory.delete(recursive: true);
      }
    },
  );
}

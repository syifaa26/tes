import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../../../core/database/app_database.dart';
import 'backup_codec.dart';
import 'backup_document.dart';

class BackupRepository {
  BackupRepository(
    this._database, {
    Future<void> Function()? prepareStations,
    BackupCodec? codec,
  }) : _prepareStations = prepareStations,
       codec = codec ?? BackupCodec();
  final AppDatabase _database;
  final Future<void> Function()? _prepareStations;
  final BackupCodec codec;

  Future<String> exportJson() async {
    final db = await _database.database;
    final data = await db.transaction(
      (txn) async => <String, Object?>{
        'format': 'qfuel.backup',
        'version': 1,
        'exported_at': DateTime.now().toUtc().toIso8601String(),
        'vehicles': await txn.query('vehicles', orderBy: 'id ASC'),
        'fuel_logs': await txn.query('fuel_logs', orderBy: 'id ASC'),
        'favorites': await txn.query(
          'station_favorites',
          orderBy: 'station_id ASC',
        ),
      },
    );
    final json = const JsonEncoder.withIndent('  ').convert(data);
    if (utf8.encode(json).length > BackupCodec.maxBytes) {
      throw const BackupException('Data melebihi batas cadangan 8 MB.');
    }
    return json;
  }

  Future<BackupPreview> preview(String json) async {
    final document = codec.decode(json);
    await _prepareStations?.call();
    final db = await _database.database;
    final known = await _knownStations(db);
    return _preview(document, known);
  }

  BackupPreview _preview(BackupDocument document, Set<String> known) =>
      BackupPreview(
        document,
        document.logs
            .where(
              (row) =>
                  row['station_id'] != null &&
                  !known.contains(row['station_id']),
            )
            .length,
        document.favorites
            .where((row) => !known.contains(row['station_id']))
            .length,
      );

  Future<BackupPreview> restore(BackupPreview preview) async {
    final document = codec.decode(preview.document.json);
    await _prepareStations?.call();
    final db = await _database.database;
    final applied = await db.transaction((txn) async {
      final known = await _knownStations(txn);
      await _deletePersonal(txn);
      for (final row in document.vehicles) {
        await txn.insert('vehicles', row);
      }
      for (final row in document.logs) {
        await txn.insert('fuel_logs', {
          ...row,
          'station_id': known.contains(row['station_id'])
              ? row['station_id']
              : null,
        });
      }
      for (final row in document.favorites) {
        if (known.contains(row['station_id'])) {
          await txn.insert('station_favorites', row);
        }
      }
      return _preview(document, known);
    });
    _database.notifyPersonalDataChanged();
    return applied;
  }

  Future<DataCounts> counts() async {
    final db = await _database.database;
    return db.transaction((txn) async {
      Future<int> count(String table) async =>
          Sqflite.firstIntValue(
            await txn.rawQuery('SELECT COUNT(*) FROM $table'),
          ) ??
          0;
      return DataCounts(
        await count('vehicles'),
        await count('fuel_logs'),
        await count('station_favorites'),
      );
    });
  }

  Future<void> clearPersonal() async {
    final db = await _database.database;
    await db.transaction(_deletePersonal);
    _database.notifyPersonalDataChanged();
  }

  Future<Set<String>> _knownStations(DatabaseExecutor db) async =>
      (await db.query(
        'stations',
        columns: ['id'],
      )).map((row) => row['id'] as String).toSet();
  Future<void> _deletePersonal(Transaction txn) async {
    await txn.delete('fuel_logs');
    await txn.delete('station_favorites');
    await txn.delete('vehicles');
  }
}

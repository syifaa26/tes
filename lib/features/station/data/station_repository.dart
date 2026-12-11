import 'dart:async';
import '../../../core/database/app_database.dart';
import '../../../core/services/location_service.dart';
import 'overpass_station_service.dart';
import 'station.dart';
import 'station_catalog.dart';

class StationRepository {
  StationRepository(
    this._database, {
    StationCatalog? catalog,
    OverpassStationService? remote,
  }) : catalog = catalog ?? StationCatalog(),
       _remote = remote {
    _personalChanges = _database.changes.listen((_) => _changes.add(null));
  }
  late final StreamSubscription<void> _personalChanges;
  final AppDatabase _database;
  final StationCatalog catalog;
  final OverpassStationService? _remote;
  final _changes = StreamController<void>.broadcast();
  Future<void>? _seeding;
  Stream<void> get changes => _changes.stream;
  Future<void> initialize() => _seeding ??= _seed();
  Future<void> _seed() async {
    try {
      await catalog.seed(await _database.database);
    } catch (_) {
      _seeding = null;
      rethrow;
    }
  }

  Future<List<Station>> list() async {
    await initialize();
    final db = await _database.database;
    final rows = await db.rawQuery(
      '''SELECT s.*, CASE WHEN f.station_id IS NULL THEN 0 ELSE 1 END AS favorite
      FROM stations s LEFT JOIN station_favorites f ON f.station_id = s.id
      ORDER BY s.name COLLATE NOCASE ASC, s.id ASC''',
    );
    return rows.map(Station.fromMap).toList();
  }

  Future<int> syncNearby(GeoPoint point) async {
    final remote = _remote;
    if (remote == null) return 0;
    await initialize();
    final fetched = await remote.fetchNearby(point);
    if (fetched.isEmpty) return 0;
    final db = await _database.database;
    await db.transaction((txn) async {
      for (final row in fetched) {
        final updated = await txn.update(
          'stations',
          row,
          where: 'id = ?',
          whereArgs: [row['id']],
        );
        if (updated == 0) await txn.insert('stations', row);
      }
    });
    return fetched.length;
  }

  Future<void> setFavorite(String id, bool favorite) async {
    await initialize();
    final db = await _database.database;
    await db.transaction((txn) async {
      if ((await txn.query(
        'stations',
        columns: ['id'],
        where: 'id = ?',
        whereArgs: [id],
      )).isEmpty) {
        throw StateError('SPBU tidak ditemukan');
      }
      if (favorite) {
        final existing = await txn.query(
          'station_favorites',
          where: 'station_id = ?',
          whereArgs: [id],
        );
        if (existing.isEmpty) {
          await txn.insert('station_favorites', {
            'station_id': id,
            'created_at': DateTime.now().toUtc().toIso8601String(),
          });
        }
      } else {
        await txn.delete(
          'station_favorites',
          where: 'station_id = ?',
          whereArgs: [id],
        );
      }
    });
    _changes.add(null);
  }

  Future<void> close() async {
    await _personalChanges.cancel();
    await _changes.close();
  }
}

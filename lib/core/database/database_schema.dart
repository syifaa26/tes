import 'package:sqflite/sqflite.dart';

abstract final class DatabaseSchema {
  static const version = 1;

  static Future<void> create(Database db, int version) async {
    final batch = db.batch();
    for (final sql in _statements) {
      batch.execute(sql);
    }
    await batch.commit(noResult: true);
  }

  static Future<void> upgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Tambahkan migrasi berurutan di sini saat versi skema bertambah.
    throw StateError('Migrasi $oldVersion ke $newVersion belum tersedia');
  }

  static const _statements = [
    '''CREATE TABLE vehicles (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      plate_number TEXT NOT NULL UNIQUE,
      vehicle_type TEXT NOT NULL CHECK(vehicle_type IN ('car', 'motorcycle')),
      nickname TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
    '''CREATE TABLE stations (
      id TEXT PRIMARY KEY NOT NULL,
      code TEXT,
      name TEXT NOT NULL,
      address TEXT NOT NULL,
      city TEXT NOT NULL,
      latitude REAL NOT NULL CHECK(latitude BETWEEN -90 AND 90),
      longitude REAL NOT NULL CHECK(longitude BETWEEN -180 AND 180),
      source TEXT NOT NULL,
      verified_at TEXT NOT NULL
    )''',
    '''CREATE TABLE fuel_logs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      vehicle_id INTEGER NOT NULL REFERENCES vehicles(id) ON DELETE RESTRICT,
      station_id TEXT REFERENCES stations(id) ON DELETE SET NULL,
      station_name TEXT,
      filled_on TEXT NOT NULL,
      odometer_km INTEGER NOT NULL CHECK(typeof(odometer_km) = 'integer' AND odometer_km >= 0),
      liters REAL NOT NULL CHECK(liters > 0 AND liters < 1.7976931348623157e308),
      total_cost_rupiah INTEGER NOT NULL CHECK(typeof(total_cost_rupiah) = 'integer' AND total_cost_rupiah > 0),
      fuel_type TEXT,
      notes TEXT,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )''',
    '''CREATE TABLE station_favorites (
      station_id TEXT PRIMARY KEY NOT NULL REFERENCES stations(id) ON DELETE CASCADE,
      created_at TEXT NOT NULL
    )''',
    'CREATE INDEX fuel_logs_vehicle_date ON fuel_logs(vehicle_id, filled_on)',
    'CREATE INDEX fuel_logs_date ON fuel_logs(filled_on)',
  ];
}

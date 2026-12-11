import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';

class StationCatalog {
  StationCatalog({Future<String> Function()? load})
    : _load =
          load ?? (() => rootBundle.loadString('assets/data/stations.json'));
  final Future<String> Function() _load;
  static const coverageWarningKm = 50;

  Future<void> seed(Database db) async {
    final value = jsonDecode(await _load()) as Map<String, dynamic>;
    if (value['schema_version'] != 1 ||
        value['catalog_version'] is! int ||
        (value['catalog_version'] as int) < 1 ||
        value['city'] != 'Balikpapan' ||
        value['stations'] is! List) {
      throw const FormatException('Format katalog tidak didukung');
    }
    final rows = <Map<String, Object?>>[];
    final ids = <String>{};
    for (final item in value['stations'] as List) {
      final row = Map<String, Object?>.from(item as Map);
      for (final key in [
        'id',
        'name',
        'address',
        'city',
        'source',
        'verified_at',
      ]) {
        if (row[key] is! String || (row[key] as String).trim().isEmpty) {
          throw const FormatException('Metadata SPBU tidak lengkap');
        }
      }
      final lat = row['latitude'], lon = row['longitude'];
      final date = DateTime.tryParse(row['verified_at'] as String);
      if (lat is! num ||
          !lat.isFinite ||
          lat < -90 ||
          lat > 90 ||
          lon is! num ||
          !lon.isFinite ||
          lon < -180 ||
          lon > 180 ||
          row['city'] != 'Balikpapan' ||
          !ids.add(row['id'] as String) ||
          date == null ||
          date.toIso8601String().substring(0, 10) != row['verified_at'] ||
          Uri.tryParse(row['source'] as String)?.scheme != 'https' ||
          (row['code'] != null && row['code'] is! String)) {
        throw const FormatException('Data SPBU tidak valid');
      }
      row.remove('osm_source');
      rows.add(row);
    }
    await db.transaction((txn) async {
      for (final row in rows) {
        final count = await txn.update(
          'stations',
          row,
          where: 'id = ?',
          whereArgs: [row['id']],
        );
        if (count == 0) await txn.insert('stations', row);
      }
    });
  }
}

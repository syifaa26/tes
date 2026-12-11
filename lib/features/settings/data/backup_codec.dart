import 'dart:convert';
import 'backup_document.dart';
import 'backup_row_validation.dart';

class BackupCodec {
  BackupCodec({DateTime Function()? now}) : _now = now ?? DateTime.now;
  final DateTime Function() _now;
  static const maxBytes = 8 * 1024 * 1024;

  BackupDocument decode(String json) {
    try {
      if (utf8.encode(json).length > maxBytes) {
        throw const BackupException('Ukuran cadangan melebihi 8 MB.');
      }
      final clean = json.startsWith('\uFEFF') ? json.substring(1) : json;
      final root = BackupRowValidation.row(jsonDecode(clean), {
        'format',
        'version',
        'exported_at',
        'vehicles',
        'fuel_logs',
        'favorites',
      });
      if (root['format'] != 'qfuel.backup' ||
          root['version'] is! int ||
          root['version'] != 1) {
        throw const BackupException(
          'Format atau versi cadangan tidak didukung.',
        );
      }
      BackupRowValidation.timestamp(root['exported_at']);
      final vehicles = _rows(
        root['vehicles'],
      ).map(BackupRowValidation.vehicle).toList();
      final logs = _rows(
        root['fuel_logs'],
      ).map((row) => BackupRowValidation.log(row, _now())).toList();
      final favorites = _rows(
        root['favorites'],
      ).map(BackupRowValidation.favorite).toList();
      _unique(vehicles.map((row) => row['id']));
      _unique(vehicles.map((row) => row['plate_number']));
      _unique(logs.map((row) => row['id']));
      _unique(favorites.map((row) => row['station_id']));
      final vehicleIds = vehicles.map((row) => row['id']).toSet();
      if (logs.any((row) => !vehicleIds.contains(row['vehicle_id']))) {
        throw const BackupException(
          'Catatan mengacu pada kendaraan yang tidak ada dalam cadangan.',
        );
      }
      _odometers(logs);
      return BackupDocument(
        json: clean,
        vehicles: vehicles,
        logs: logs,
        favorites: favorites,
      );
    } on BackupException {
      rethrow;
    } catch (_) {
      throw const BackupException(
        'Berkas bukan cadangan JSON Q-Fuel yang valid.',
      );
    }
  }

  static List<dynamic> _rows(Object? value) {
    if (value is! List || value.length > 50000) {
      throw const BackupException(
        'Daftar cadangan tidak valid atau terlalu besar.',
      );
    }
    return value;
  }

  static void _unique(Iterable<Object?> values) {
    final seen = <Object?>{};
    if (values.any((value) => !seen.add(value))) {
      throw const BackupException(
        'Cadangan memiliki ID, plat atau favorit ganda.',
      );
    }
  }

  static void _odometers(List<Map<String, Object?>> logs) {
    final ordered = [...logs]
      ..sort((a, b) {
        var compare = (a['filled_on'] as String).compareTo(
          b['filled_on'] as String,
        );
        if (compare == 0) {
          compare = (a['created_at'] as String).compareTo(
            b['created_at'] as String,
          );
        }
        return compare != 0
            ? compare
            : (a['id'] as int).compareTo(b['id'] as int);
      });
    final last = <int, int>{};
    for (final row in ordered) {
      final id = row['vehicle_id'] as int, odo = row['odometer_km'] as int;
      if (odo < (last[id] ?? 0)) {
        throw const BackupException(
          'Urutan odometer kendaraan dalam cadangan menurun.',
        );
      }
      last[id] = odo;
    }
  }
}

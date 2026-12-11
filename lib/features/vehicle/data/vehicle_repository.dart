import 'package:sqflite/sqflite.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/plate_validator.dart';
import 'vehicle.dart';

class VehicleException implements Exception {
  const VehicleException(this.message);
  final String message;
}

class VehicleRepository {
  VehicleRepository(this._database);
  final AppDatabase _database;
  Stream<void> get changes => _database.changes;

  Future<List<Vehicle>> list() async {
    final db = await _database.database;
    final rows = await db.query(
      'vehicles',
      orderBy: 'plate_number ASC, id ASC',
    );
    return rows.map(Vehicle.fromMap).toList(growable: false);
  }

  Future<void> save({
    int? id,
    required String plateNumber,
    required String vehicleType,
    String? nickname,
  }) async {
    final plate = PlateValidator.normalize(plateNumber);
    final error = PlateValidator.validate(plate);
    if (error != null) throw VehicleException(error);
    if (!['car', 'motorcycle'].contains(vehicleType)) {
      throw const VehicleException('Pilih jenis kendaraan yang valid');
    }
    final db = await _database.database;
    try {
      await db.transaction((txn) async {
        final duplicate = await txn.query(
          'vehicles',
          columns: ['id'],
          where: 'plate_number = ? AND id != ?',
          whereArgs: [plate, id ?? -1],
        );
        if (duplicate.isNotEmpty) {
          throw const VehicleException('Plat nomor sudah terdaftar');
        }
        final now = DateTime.now().toUtc().toIso8601String();
        final name = nickname?.trim();
        final values = <String, Object?>{
          'plate_number': plate,
          'vehicle_type': vehicleType,
          'nickname': name == null || name.isEmpty ? null : name,
          'updated_at': now,
        };
        if (id == null) {
          await txn.insert('vehicles', {...values, 'created_at': now});
        } else {
          final count = await txn.update(
            'vehicles',
            values,
            where: 'id = ?',
            whereArgs: [id],
          );
          if (count != 1) {
            throw const VehicleException(
              'Kendaraan tidak ditemukan. Muat ulang daftar.',
            );
          }
        }
      });
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw const VehicleException('Plat nomor sudah terdaftar');
      }
      rethrow;
    }
  }

  Future<void> delete(int id) async {
    final db = await _database.database;
    await db.transaction((txn) async {
      final logs = await txn.query(
        'fuel_logs',
        columns: ['id'],
        where: 'vehicle_id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (logs.isNotEmpty) {
        throw const VehicleException(
          'Kendaraan memiliki catatan BBM. Hapus catatan pengisiannya terlebih dahulu.',
        );
      }
      final count = await txn.delete(
        'vehicles',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (count != 1) throw const VehicleException('Kendaraan tidak ditemukan');
    });
  }
}

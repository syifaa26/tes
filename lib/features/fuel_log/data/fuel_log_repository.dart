import '../../../core/database/app_database.dart';
import 'fuel_log.dart';
import 'fuel_log_validation.dart';

class FuelLogRepository {
  FuelLogRepository(
    this._database, {
    DateTime Function()? now,
    Future<void> Function()? prepareStations,
  }) : _now = now ?? DateTime.now,
       _prepareStations = prepareStations;
  final AppDatabase _database;
  Stream<void> get changes => _database.changes;
  final DateTime Function() _now;
  final Future<void> Function()? _prepareStations;

  Future<List<FuelStationOption>> stations() async {
    await _prepareStations?.call();
    final db = await _database.database;
    final rows = await db.query(
      'stations',
      columns: ['id', 'name'],
      orderBy: 'name ASC, id ASC',
    );
    return rows
        .map(
          (row) =>
              FuelStationOption(row['id'] as String, row['name'] as String),
        )
        .toList();
  }

  Future<FuelLogPage> list(DateTime month, {int? vehicleId}) async {
    final start = FuelLogValidation.dateText(DateTime(month.year, month.month));
    final end = FuelLogValidation.dateText(
      DateTime(month.year, month.month + 1),
    );
    final where =
        'f.filled_on >= ? AND f.filled_on < ?'
        '${vehicleId == null ? '' : ' AND f.vehicle_id = ?'}';
    final args = <Object>[start, end, ?vehicleId];
    final db = await _database.database;
    return db.transaction((txn) async {
      final rows = await txn.rawQuery(
        '''SELECT f.*, v.plate_number
        FROM fuel_logs f JOIN vehicles v ON v.id = f.vehicle_id
        WHERE $where ORDER BY f.filled_on DESC, f.created_at DESC, f.id DESC''',
        args,
      );
      final summary = (await txn.rawQuery('''SELECT
        COALESCE(SUM(f.total_cost_rupiah), 0) AS cost,
        COALESCE(SUM(f.liters), 0) AS liters, COUNT(*) AS count
        FROM fuel_logs f WHERE $where''', args)).single;
      return FuelLogPage(
        rows.map(FuelLog.fromMap).toList(),
        summary['cost'] as int,
        (summary['liters'] as num).toDouble(),
        summary['count'] as int,
      );
    });
  }

  Future<void> save(FuelLogInput input, {int? id}) async {
    FuelLogValidation.date(input.filledOn, _now());
    final odo = FuelLogValidation.integer(
      input.odometer,
      'Odometer',
      zeroAllowed: true,
    );
    final liters = FuelLogValidation.liters(input.liters);
    final cost = FuelLogValidation.integer(input.cost, 'Pembayaran');
    final db = await _database.database;
    await db.transaction((txn) async {
      if ((await txn.query(
        'vehicles',
        where: 'id = ?',
        whereArgs: [input.vehicleId],
      )).isEmpty) {
        throw const FuelLogException('Pilih kendaraan yang masih terdaftar');
      }
      final stamp = _now().toUtc().toIso8601String();
      String? optional(String? value) =>
          value == null || value.trim().isEmpty ? null : value.trim();
      var stationName = optional(input.stationName);
      if (input.stationId != null) {
        final station = await txn.query(
          'stations',
          columns: ['name'],
          where: 'id = ?',
          whereArgs: [input.stationId],
        );
        if (station.isEmpty) {
          throw const FuelLogException(
            'SPBU tidak ditemukan. Pilih ulang atau isi nama manual.',
          );
        }
        stationName = station.single['name'] as String;
      }
      final values = <String, Object?>{
        'vehicle_id': input.vehicleId,
        'filled_on': input.filledOn,
        'odometer_km': odo,
        'liters': liters,
        'total_cost_rupiah': cost,
        'station_id': input.stationId,
        'station_name': stationName,
        'fuel_type': optional(input.fuelType),
        'notes': optional(input.notes),
        'updated_at': stamp,
      };
      if (id == null) {
        await txn.insert('fuel_logs', {...values, 'created_at': stamp});
      } else {
        final count = await txn.update(
          'fuel_logs',
          values,
          where: 'id = ?',
          whereArgs: [id],
        );
        if (count != 1) {
          throw const FuelLogException(
            'Catatan tidak ditemukan. Muat ulang riwayat.',
          );
        }
      }
      final ordered = await txn.query(
        'fuel_logs',
        columns: ['odometer_km'],
        where: 'vehicle_id = ?',
        whereArgs: [input.vehicleId],
        orderBy: 'filled_on ASC, created_at ASC, id ASC',
      );
      int previous = 0;
      for (final row in ordered) {
        final value = row['odometer_km'] as int;
        if (value < previous) {
          throw const FuelLogException(
            'Odometer harus berurutan sesuai tanggal dan urutan pengisian kendaraan ini. Periksa catatan sebelum dan sesudahnya.',
          );
        }
        previous = value;
      }
    });
  }

  Future<void> delete(int id) async {
    final db = await _database.database;
    final count = await db.delete(
      'fuel_logs',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count != 1) {
      throw const FuelLogException(
        'Catatan tidak ditemukan. Muat ulang riwayat.',
      );
    }
  }
}

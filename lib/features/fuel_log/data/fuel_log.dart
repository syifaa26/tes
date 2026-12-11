class FuelLogException implements Exception {
  const FuelLogException(this.message);
  final String message;
}

class FuelStationOption {
  const FuelStationOption(this.id, this.name);
  final String id, name;
}

class FuelLog {
  const FuelLog({
    required this.id,
    required this.vehicleId,
    required this.filledOn,
    required this.odometerKm,
    required this.liters,
    required this.totalCostRupiah,
    required this.createdAt,
    this.stationId,
    this.stationName,
    this.fuelType,
    this.notes,
    this.plateNumber = '',
  });

  final int id, vehicleId, odometerKm, totalCostRupiah;
  final double liters;
  final String filledOn, createdAt, plateNumber;
  final String? stationId, stationName, fuelType, notes;

  factory FuelLog.fromMap(Map<String, Object?> row) => FuelLog(
    id: row['id'] as int,
    vehicleId: row['vehicle_id'] as int,
    filledOn: row['filled_on'] as String,
    odometerKm: row['odometer_km'] as int,
    liters: (row['liters'] as num).toDouble(),
    totalCostRupiah: row['total_cost_rupiah'] as int,
    createdAt: row['created_at'] as String,
    stationId: row['station_id'] as String?,
    stationName: row['station_name'] as String?,
    fuelType: row['fuel_type'] as String?,
    notes: row['notes'] as String?,
    plateNumber: row['plate_number'] as String? ?? '',
  );
}

class FuelLogInput {
  const FuelLogInput({
    required this.vehicleId,
    required this.filledOn,
    required this.odometer,
    required this.liters,
    required this.cost,
    this.stationId,
    this.stationName,
    this.fuelType,
    this.notes,
  });
  final int vehicleId;
  final String filledOn, odometer, liters, cost;
  final String? stationId, stationName, fuelType, notes;
}

class FuelLogPage {
  const FuelLogPage(this.logs, this.cost, this.liters, this.count);
  final List<FuelLog> logs;
  final int cost, count;
  final double liters;
}

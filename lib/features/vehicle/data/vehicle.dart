class Vehicle {
  const Vehicle({
    required this.id,
    required this.plateNumber,
    required this.vehicleType,
    required this.createdAt,
    required this.updatedAt,
    this.nickname,
  });

  final int id;
  final String plateNumber;
  final String vehicleType;
  final String? nickname;
  final String createdAt;
  final String updatedAt;

  factory Vehicle.fromMap(Map<String, Object?> map) => Vehicle(
    id: map['id'] as int,
    plateNumber: map['plate_number'] as String,
    vehicleType: map['vehicle_type'] as String,
    nickname: map['nickname'] as String?,
    createdAt: map['created_at'] as String,
    updatedAt: map['updated_at'] as String,
  );
}

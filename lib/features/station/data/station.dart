class Station {
  const Station({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.source,
    required this.checkedOn,
    this.code,
    this.favorite = false,
  });
  final String id, name, address, city, source, checkedOn;
  final String? code;
  final double latitude, longitude;
  final bool favorite;

  factory Station.fromMap(Map<String, Object?> map) => Station(
    id: map['id'] as String,
    name: map['name'] as String,
    address: map['address'] as String,
    city: map['city'] as String,
    latitude: (map['latitude'] as num).toDouble(),
    longitude: (map['longitude'] as num).toDouble(),
    source: map['source'] as String,
    checkedOn: map['verified_at'] as String,
    code: map['code'] as String?,
    favorite: map['favorite'] == 1,
  );
}

import 'dart:math' as math;
import '../../../core/services/location_service.dart';
import 'station.dart';

abstract final class StationDistance {
  static double kilometers(GeoPoint point, Station station) {
    const radians = math.pi / 180;
    final lat = (station.latitude - point.latitude) * radians;
    final lon = (station.longitude - point.longitude) * radians;
    final a =
        math.pow(math.sin(lat / 2), 2) +
        math.cos(point.latitude * radians) *
            math.cos(station.latitude * radians) *
            math.pow(math.sin(lon / 2), 2);
    return 6371.0088 * 2 * math.asin(math.sqrt(a.clamp(0, 1)));
  }
}

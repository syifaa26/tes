import 'dart:convert';
import 'dart:math' as math;
import 'package:http/http.dart' as http;
import '../../../core/services/location_service.dart';

class OverpassStationService {
  OverpassStationService({http.Client? client})
    : _client = client ?? http.Client();
  final http.Client _client;

  static const searchRadiusKm = 15.0;

  Future<List<Map<String, Object?>>> fetchNearby(
    GeoPoint point, {
    double radiusKm = searchRadiusKm,
  }) async {
    final latDelta = radiusKm / 111.0;
    final cosLat = math.cos(point.latitude * math.pi / 180.0).abs();
    final lonDelta = radiusKm / (111.0 * (cosLat < 0.01 ? 0.01 : cosLat));

    final left = (point.longitude - lonDelta).clamp(-180.0, 180.0);
    final right = (point.longitude + lonDelta).clamp(-180.0, 180.0);
    final top = (point.latitude + latDelta).clamp(-90.0, 90.0);
    final bottom = (point.latitude - latDelta).clamp(-90.0, 90.0);

    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'format': 'jsonv2',
      'q': 'fuel',
      'viewbox': '$left,$top,$right,$bottom',
      'bounded': '1',
      'limit': '50',
      'addressdetails': '1',
    });

    final response = await _client
        .get(
          uri,
          headers: {
            'Accept': 'application/json',
            'User-Agent': 'QFuelApp/1.0 (Android; Flutter)',
          },
        )
        .timeout(const Duration(seconds: 12));

    if (response.statusCode != 200) {
      throw StateError('HTTP ${response.statusCode}');
    }
    return parseResponse(response.body);
  }

  static List<Map<String, Object?>> parseResponse(String body) {
    final decoded = jsonDecode(body);
    if (decoded is List) {
      return _parseNominatim(decoded);
    }
    if (decoded is Map && decoded['elements'] is List) {
      return _parseOverpass(decoded['elements'] as List);
    }
    throw const FormatException('Respons peta tidak valid');
  }

  static List<Map<String, Object?>> _parseNominatim(List items) {
    final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);
    final rows = <Map<String, Object?>>[];
    final seen = <String>{};

    for (final raw in items) {
      if (raw is! Map) continue;
      final category = raw['category']?.toString();
      final placeType = raw['type']?.toString();
      if (category != null && placeType != null && placeType != 'fuel') {
        continue;
      }
      final osmType = raw['osm_type']?.toString() ?? 'node';
      final osmId = raw['osm_id'] ?? raw['place_id'];
      if (osmId == null) continue;

      final id = 'osm-$osmType-$osmId';
      if (!seen.add(id)) continue;

      final lat = double.tryParse(raw['lat']?.toString() ?? '');
      final lon = double.tryParse(raw['lon']?.toString() ?? '');
      if (lat == null ||
          lon == null ||
          !lat.isFinite ||
          !lon.isFinite ||
          lat < -90 ||
          lat > 90 ||
          lon < -180 ||
          lon > 180) {
        continue;
      }

      final addr = raw['address'] is Map
          ? Map<String, Object?>.from(raw['address'] as Map)
          : const <String, Object?>{};
      final name = _pick(raw, ['name']) ??
          _pick(addr, ['amenity', 'shop']) ??
          'SPBU';
      final display = _pick(raw, ['display_name']);
      final cleanAddress = _buildNominatimAddress(addr, name, display, lat, lon);
      final city = _pick(addr, [
            'city',
            'town',
            'municipality',
            'county',
            'city_district',
            'state_district',
            'state',
          ]) ??
          'Sekitar lokasi';

      rows.add({
        'id': id,
        'code': null,
        'name': name,
        'address': cleanAddress,
        'city': city,
        'latitude': lat,
        'longitude': lon,
        'source': 'https://www.openstreetmap.org/$osmType/$osmId',
        'verified_at': today,
      });
    }
    return rows;
  }

  static String _buildNominatimAddress(
    Map<String, Object?> addr,
    String name,
    String? display,
    double lat,
    double lon,
  ) {
    final parts = <String>[
      ?_pick(addr, ['road', 'pedestrian']),
      ?_pick(addr, ['suburb', 'village', 'neighbourhood', 'quarter']),
      ?_pick(addr, ['city_district', 'subdistrict']),
      ?_pick(addr, ['city', 'town', 'county']),
      ?_pick(addr, ['state']),
    ];
    if (parts.isNotEmpty) return parts.join(', ');
    if (display != null) {
      final prefix = '$name, ';
      return display.startsWith(prefix)
          ? display.substring(prefix.length)
          : display;
    }
    return 'Koordinat ${lat.toStringAsFixed(5)}, ${lon.toStringAsFixed(5)}';
  }

  static List<Map<String, Object?>> _parseOverpass(List elements) {
    final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);
    final rows = <Map<String, Object?>>[];
    final seen = <String>{};

    for (final raw in elements) {
      if (raw is! Map) continue;
      final type = raw['type']?.toString();
      final rawId = raw['id'];
      if (type == null || rawId == null) continue;

      final id = 'osm-$type-$rawId';
      if (!seen.add(id)) continue;

      final center = raw['center'] is Map ? raw['center'] as Map : null;
      final lat = (raw['lat'] ?? center?['lat']);
      final lon = (raw['lon'] ?? center?['lon']);
      if (lat is! num ||
          lon is! num ||
          !lat.isFinite ||
          !lon.isFinite ||
          lat < -90 ||
          lat > 90 ||
          lon < -180 ||
          lon > 180) {
        continue;
      }

      final tags = raw['tags'] is Map
          ? Map<String, Object?>.from(raw['tags'] as Map)
          : const <String, Object?>{};
      rows.add({
        'id': id,
        'code': _pick(tags, ['ref']),
        'name':
            _pick(tags, ['name', 'official_name', 'brand', 'operator']) ??
            'SPBU',
        'address':
            _pick(tags, ['addr:full', 'addr:street']) ??
            'Koordinat ${lat.toDouble().toStringAsFixed(5)}, ${lon.toDouble().toStringAsFixed(5)}',
        'city':
            _pick(tags, ['addr:city', 'addr:regency', 'addr:district']) ??
            'Sekitar lokasi',
        'latitude': lat.toDouble(),
        'longitude': lon.toDouble(),
        'source': 'https://www.openstreetmap.org/$type/$rawId',
        'verified_at': today,
      });
    }
    return rows;
  }

  static String? _pick(Map map, List<String> keys) {
    for (final key in keys) {
      final value = map[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }
}

import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:q_fuel/core/services/location_service.dart';
import 'package:q_fuel/core/services/station_actions.dart';
import 'package:q_fuel/features/station/data/overpass_station_service.dart';
import 'package:q_fuel/features/station/data/station.dart';
import 'package:q_fuel/features/station/data/station_distance.dart';

class _DeviceLocation extends GeolocatorPlatform {
  LocationPermission permission = LocationPermission.denied;
  bool enabled = true, timesOut = false;
  int prompts = 0, reads = 0;
  LocationSettings? settings;
  @override
  Future<bool> isLocationServiceEnabled() async => enabled;
  @override
  Future<LocationPermission> checkPermission() async => permission;
  @override
  Future<LocationPermission> requestPermission() async {
    prompts++;
    return permission;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    reads++;
    settings = locationSettings;
    if (timesOut) throw TimeoutException('Lokasi tidak tersedia');
    return Position(
      longitude: 116.85,
      latitude: -1.26,
      timestamp: DateTime.now(),
      accuracy: 50,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }
}

void main() {
  late GeolocatorPlatform previous;
  late _DeviceLocation device;
  setUp(() {
    previous = GeolocatorPlatform.instance;
    device = _DeviceLocation();
    GeolocatorPlatform.instance = device;
  });
  tearDown(() => GeolocatorPlatform.instance = previous);

  test(
    'izin ditolak tidak meminta berulang dan tidak membaca posisi',
    () async {
      final service = LocationService();
      expect(device.prompts, 0);
      for (var i = 0; i < 2; i++) {
        await expectLater(
          service.locate(),
          throwsA(
            isA<LocationFailure>().having(
              (e) => e.issue,
              'issue',
              LocationIssue.denied,
            ),
          ),
        );
      }
      expect(device.prompts, 1);
      expect(device.reads, 0);
    },
  );
  test('GPS mati dan izin permanen mempunyai kegagalan berbeda', () async {
    device.enabled = false;
    await expectLater(
      LocationService().locate(),
      throwsA(
        isA<LocationFailure>().having(
          (e) => e.issue,
          'issue',
          LocationIssue.disabled,
        ),
      ),
    );
    device.enabled = true;
    device.permission = LocationPermission.deniedForever;
    await expectLater(
      LocationService().locate(),
      throwsA(
        isA<LocationFailure>().having(
          (e) => e.issue,
          'issue',
          LocationIssue.permanent,
        ),
      ),
    );
    expect(device.prompts, 0);
    expect(device.reads, 0);
  });
  test(
    'izin saat digunakan membaca satu posisi dengan batas 15 detik',
    () async {
      device.permission = LocationPermission.whileInUse;
      final point = await LocationService().locate();
      expect(point.latitude, -1.26);
      expect(device.reads, 1);
      expect(device.settings!.timeLimit, const Duration(seconds: 15));
    },
  );
  test('timeout diterjemahkan tanpa posisi pengganti', () async {
    device.permission = LocationPermission.whileInUse;
    device.timesOut = true;
    await expectLater(
      LocationService().locate(),
      throwsA(
        isA<LocationFailure>().having(
          (e) => e.issue,
          'issue',
          LocationIssue.timeout,
        ),
      ),
    );
  });

  const station = Station(
    id: 'test',
    name: 'SPBU & Uji',
    address: 'Alamat uji',
    city: 'Balikpapan',
    latitude: 0,
    longitude: 1,
    source: 'https://example.org',
    checkedOn: '2026-11-23',
  );
  test('Haversine titik sama dan referensi satu derajat ekuator', () {
    expect(StationDistance.kilometers(const GeoPoint(0, 1), station), 0);
    expect(
      StationDistance.kilometers(const GeoPoint(0, 0), station),
      closeTo(111.195, 0.001),
    );
    expect(const GeoPoint(double.nan, 1).valid, isFalse);
  });
  test('navigasi mencoba aplikasi lalu HTTPS, hanya mengirim tujuan', () async {
    final uris = <Uri>[];
    final actions = StationActions(
      launch: (uri) async {
        uris.add(uri);
        return uri.scheme == 'https';
      },
    );
    expect(await actions.navigate(station), isTrue);
    expect(uris.first.scheme, 'geo');
    expect(uris.first.queryParameters['q'], contains('SPBU & Uji'));
    expect(uris.last.queryParameters['destination'], '0.0,1.0');
    expect(uris.last.queryParameters.containsKey('origin'), isFalse);
  });
  test(
    'navigasi gagal kedua aplikasi mengembalikan false untuk fallback salin',
    () async {
      final actions = StationActions(
        launch: (_) async => throw StateError('Tidak tersedia'),
      );
      expect(await actions.navigate(station), isFalse);
    },
  );
  test('parser Overpass membaca node dan way center dari kota mana pun', () {
    const sample = '''
    {
      "elements": [
        {
          "type": "node",
          "id": 101,
          "lat": 35.6895,
          "lon": 139.6917,
          "tags": {
            "name": "ENEOS Shinjuku",
            "ref": "TK-01",
            "addr:street": "Yasukuni-dori",
            "addr:city": "Tokyo"
          }
        },
        {
          "type": "way",
          "id": 202,
          "center": {"lat": -6.2088, "lon": 106.8456},
          "tags": {
            "brand": "Shell",
            "addr:district": "Menteng"
          }
        }
      ]
    }
    ''';
    final rows = OverpassStationService.parseResponse(sample);
    expect(rows.length, 2);
    expect(rows[0]['id'], 'osm-node-101');
    expect(rows[0]['name'], 'ENEOS Shinjuku');
    expect(rows[0]['city'], 'Tokyo');
    expect(rows[0]['code'], 'TK-01');
    expect(rows[1]['id'], 'osm-way-202');
    expect(rows[1]['name'], 'Shell');
    expect(rows[1]['latitude'], -6.2088);
  });
}

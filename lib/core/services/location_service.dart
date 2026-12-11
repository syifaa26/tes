import 'dart:async';
import 'package:geolocator/geolocator.dart';

class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);
  final double latitude, longitude;
  bool get valid =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;
}

enum LocationIssue { denied, permanent, disabled, timeout, unavailable }

class LocationFailure implements Exception {
  const LocationFailure(this.issue);
  final LocationIssue issue;
}

class LocationService {
  static const positionTimeout = Duration(seconds: 15);
  bool _prompted = false;
  Future<GeoPoint> locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const LocationFailure(LocationIssue.disabled);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && !_prompted) {
        _prompted = true;
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        throw const LocationFailure(LocationIssue.permanent);
      }
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        throw const LocationFailure(LocationIssue.denied);
      }
      final result = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: positionTimeout,
        ),
      );
      final point = GeoPoint(result.latitude, result.longitude);
      if (!point.valid) throw const LocationFailure(LocationIssue.unavailable);
      return point;
    } on LocationFailure {
      rethrow;
    } on TimeoutException {
      throw const LocationFailure(LocationIssue.timeout);
    } catch (_) {
      throw const LocationFailure(LocationIssue.unavailable);
    }
  }

  Future<bool> settings(LocationIssue issue) async {
    try {
      return issue == LocationIssue.disabled
          ? await Geolocator.openLocationSettings()
          : await Geolocator.openAppSettings();
    } catch (_) {
      return false;
    }
  }
}

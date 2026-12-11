import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../features/station/data/station.dart';

typedef ExternalLauncher = Future<bool> Function(Uri uri);

class StationActions {
  StationActions({ExternalLauncher? launch}) : _launch = launch ?? _external;
  final ExternalLauncher _launch;
  static Future<bool> _external(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  Future<bool> navigate(Station station) async {
    final coordinates = '${station.latitude},${station.longitude}';
    final choices = [
      Uri(
        scheme: 'geo',
        path: coordinates,
        queryParameters: {'q': '$coordinates (${station.name})'},
      ),
      Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': coordinates,
      }),
    ];
    for (final uri in choices) {
      try {
        if (await _launch(uri)) return true;
      } catch (_) {
        continue;
      }
    }
    return false;
  }

  Future<void> copyStation(Station station) => copyText(
    '${station.name}\n${station.address}\n${station.latitude},${station.longitude}',
  );
  Future<void> copyText(String text) =>
      Clipboard.setData(ClipboardData(text: text));
}

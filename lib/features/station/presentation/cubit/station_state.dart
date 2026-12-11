import '../../../../core/services/location_service.dart';
import '../../data/station.dart';
import '../../data/station_catalog.dart';
import '../../data/station_distance.dart';

class StationState {
  const StationState({
    this.stations = const [],
    this.loading = false,
    this.locating = false,
    this.query = '',
    this.onlyFavorites = false,
    this.point,
    this.issue,
    this.error,
    this.savingFavorite = false,
  });
  final List<Station> stations;
  final bool loading, locating, onlyFavorites, savingFavorite;
  final String query;
  final GeoPoint? point;
  final LocationIssue? issue;
  final String? error;

  List<Station> get visible {
    final keyword = query.trim().toLowerCase();
    final result = stations
        .where(
          (s) =>
              (!onlyFavorites || s.favorite) &&
              [
                s.name,
                s.code ?? '',
                s.address,
              ].any((v) => v.toLowerCase().contains(keyword)),
        )
        .toList();
    result.sort((a, b) {
      if (point != null) {
        final distance = StationDistance.kilometers(
          point!,
          a,
        ).compareTo(StationDistance.kilometers(point!, b));
        if (distance != 0) return distance;
      }
      final name = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return name != 0 ? name : a.id.compareTo(b.id);
    });
    return result;
  }

  bool get outsideCoverage =>
      point != null &&
      stations.isNotEmpty &&
      stations.every(
        (s) =>
            StationDistance.kilometers(point!, s) >
            StationCatalog.coverageWarningKm,
      );

  StationState copy({
    List<Station>? stations,
    bool? loading,
    bool? locating,
    String? query,
    bool? onlyFavorites,
    GeoPoint? point,
    bool clearPoint = false,
    LocationIssue? issue,
    String? error,
    bool? savingFavorite,
  }) => StationState(
    stations: stations ?? this.stations,
    loading: loading ?? this.loading,
    locating: locating ?? this.locating,
    query: query ?? this.query,
    onlyFavorites: onlyFavorites ?? this.onlyFavorites,
    point: clearPoint ? null : point ?? this.point,
    issue: issue,
    error: error,
    savingFavorite: savingFavorite ?? this.savingFavorite,
  );
}

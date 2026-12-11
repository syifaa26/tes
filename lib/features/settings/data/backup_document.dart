class BackupException implements Exception {
  const BackupException(this.message);
  final String message;
}

class DataCounts {
  const DataCounts(this.vehicles, this.logs, this.favorites);
  final int vehicles, logs, favorites;
}

class BackupDocument {
  BackupDocument({
    required this.json,
    required List<Map<String, Object?>> vehicles,
    required List<Map<String, Object?>> logs,
    required List<Map<String, Object?>> favorites,
  }) : vehicles = _freeze(vehicles),
       logs = _freeze(logs),
       favorites = _freeze(favorites);
  final String json;
  final List<Map<String, Object?>> vehicles, logs, favorites;
  DataCounts get counts =>
      DataCounts(vehicles.length, logs.length, favorites.length);
  static List<Map<String, Object?>> _freeze(List<Map<String, Object?>> rows) =>
      List.unmodifiable(
        rows.map((row) => Map<String, Object?>.unmodifiable(row)),
      );
}

class BackupPreview {
  const BackupPreview(
    this.document,
    this.unknownStations,
    this.unknownFavorites,
  );
  final BackupDocument document;
  final int unknownStations, unknownFavorites;
}

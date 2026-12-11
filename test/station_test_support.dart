import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:q_fuel/core/database/app_database.dart';
import 'package:q_fuel/core/services/location_service.dart';
import 'package:q_fuel/core/services/station_actions.dart';
import 'package:q_fuel/features/station/data/station.dart';
import 'package:q_fuel/features/station/data/station_catalog.dart';
import 'package:q_fuel/features/station/data/station_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

String catalogJson() => File('assets/data/stations.json').readAsStringSync();

class TestStations extends StationRepository {
  TestStations()
    : super(
        AppDatabase(factory: databaseFactoryFfi),
        catalog: StationCatalog(load: () async => catalogJson()),
      );
  final _events = StreamController<void>.broadcast();
  final favorites = <String>{};
  bool failLoad = false, failSave = false;
  @override
  Stream<void> get changes => _events.stream;
  @override
  Future<List<Station>> list() async {
    if (failLoad) throw StateError('Tidak tersedia');
    final rows = (jsonDecode(catalogJson()) as Map)['stations'] as List;
    return rows
        .map(
          (row) => Station.fromMap({
            ...Map<String, Object?>.from(row as Map),
            'favorite': favorites.contains(row['id']) ? 1 : 0,
          }),
        )
        .toList();
  }

  @override
  Future<void> setFavorite(String id, bool favorite) async {
    if (failSave) throw StateError('Gagal simpan');
    if (favorite) {
      favorites.add(id);
    } else {
      favorites.remove(id);
    }
    _events.add(null);
  }

  @override
  Future<void> close() async {
    await _events.close();
    await super.close();
  }
}

class TestLocation extends LocationService {
  int calls = 0;
  GeoPoint point = const GeoPoint(-1.26492, 116.85959);
  LocationIssue? failure;
  @override
  Future<GeoPoint> locate() async {
    calls++;
    if (failure != null) throw LocationFailure(failure!);
    return point;
  }
}

class StationTestProviders extends StatelessWidget {
  const StationTestProviders({
    super.key,
    required this.child,
    this.repository,
    this.location,
    this.actions,
  });
  final Widget child;
  final TestStations? repository;
  final TestLocation? location;
  final StationActions? actions;
  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<StationRepository>(
        create: (_) => repository ?? TestStations(),
        dispose: (value) => value.close(),
      ),
      RepositoryProvider<LocationService>(
        create: (_) => location ?? TestLocation(),
      ),
      RepositoryProvider<StationActions>(
        create: (_) => actions ?? StationActions(launch: (_) async => false),
      ),
    ],
    child: child,
  );
}

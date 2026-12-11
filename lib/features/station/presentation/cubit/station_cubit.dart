import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/services/station_actions.dart';
import '../../data/station.dart';
import '../../data/station_repository.dart';
import 'station_state.dart';
export 'station_state.dart';

class StationCubit extends Cubit<StationState> {
  StationCubit(this.repository, this.location, this.actions)
    : super(const StationState()) {
    _subscription = repository.changes.listen((_) => load());
  }
  final StationRepository repository;
  final LocationService location;
  final StationActions actions;
  late final StreamSubscription<void> _subscription;
  int _request = 0;

  Future<void> load() async {
    final request = ++_request;
    emit(state.copy(loading: true, issue: state.issue));
    try {
      final stations = await repository.list();
      if (!isClosed && request == _request) {
        emit(
          state.copy(stations: stations, loading: false, issue: state.issue),
        );
      }
    } catch (_) {
      if (!isClosed && request == _request) {
        emit(
          state.copy(
            loading: false,
            issue: state.issue,
            error: 'Katalog SPBU gagal dimuat. Coba lagi.',
          ),
        );
      }
    }
  }

  void search(String query) =>
      emit(state.copy(query: query, issue: state.issue));
  void favorites(bool only) =>
      emit(state.copy(onlyFavorites: only, issue: state.issue));
  Future<void> favorite(Station station) async {
    if (state.savingFavorite) return;
    emit(state.copy(savingFavorite: true, issue: state.issue));
    try {
      await repository.setFavorite(station.id, !station.favorite);
      if (!isClosed) await load();
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copy(
            error: 'Favorit gagal disimpan. Coba lagi.',
            issue: state.issue,
          ),
        );
      }
    } finally {
      if (!isClosed) {
        emit(
          state.copy(
            savingFavorite: false,
            error: state.error,
            issue: state.issue,
          ),
        );
      }
    }
  }

  Future<void> nearest() async {
    if (state.locating) return;
    emit(state.copy(locating: true, clearPoint: true));
    try {
      final point = await location.locate();
      if (!point.valid) throw const LocationFailure(LocationIssue.unavailable);
      try {
        await repository.syncNearby(point);
      } catch (_) {
        // Tetap tampilkan katalog lokal yang sudah tersimpan bila offline.
      }
      final stations = await repository.list();
      if (!isClosed) {
        emit(state.copy(stations: stations, point: point, locating: false));
      }
    } catch (error) {
      if (!isClosed) {
        emit(
          state.copy(
            locating: false,
            clearPoint: true,
            issue: error is LocationFailure
                ? error.issue
                : LocationIssue.unavailable,
          ),
        );
      }
    }
  }

  Future<bool> openSettings() async =>
      state.issue != null && await location.settings(state.issue!);
  Future<bool> navigate(Station station) => actions.navigate(station);
  Future<bool> copyStation(Station station) async {
    try {
      await actions.copyStation(station);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}

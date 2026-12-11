import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import '../../data/vehicle.dart';
import '../../data/vehicle_repository.dart';

enum VehicleStatus { loading, loaded, error }

class VehicleState {
  const VehicleState({
    this.status = VehicleStatus.loading,
    this.vehicles = const [],
    this.busy = false,
    this.message,
  });
  final VehicleStatus status;
  final List<Vehicle> vehicles;
  final bool busy;
  final String? message;
}

class VehicleCubit extends Cubit<VehicleState> {
  VehicleCubit(this._repository) : super(const VehicleState()) {
    _changes = _repository.changes.listen((_) => load(force: true));
  }
  late final StreamSubscription<void> _changes;
  @override
  Future<void> close() async {
    await _changes.cancel();
    await super.close();
  }

  final VehicleRepository _repository;
  int _request = 0;

  Future<void> load({bool force = false}) async {
    if (state.busy && !force) return;
    final request = ++_request;
    emit(VehicleState(vehicles: state.vehicles));
    try {
      final vehicles = await _repository.list();
      if (!isClosed && request == _request) {
        emit(VehicleState(status: VehicleStatus.loaded, vehicles: vehicles));
      }
    } catch (_) {
      if (!isClosed && request == _request) {
        emit(
          const VehicleState(
            status: VehicleStatus.error,
            message:
                'Data kendaraan tidak dapat dibaca dari perangkat. Coba lagi.',
          ),
        );
      }
    }
  }

  Future<void> delete(int id) async {
    if (state.busy) return;
    final request = ++_request;
    final vehicles = state.vehicles;
    emit(
      VehicleState(
        status: VehicleStatus.loaded,
        vehicles: vehicles,
        busy: true,
      ),
    );
    try {
      await _repository.delete(id);
      final refreshed = await _repository.list();
      if (!isClosed && request == _request) {
        emit(VehicleState(status: VehicleStatus.loaded, vehicles: refreshed));
      }
    } catch (error) {
      if (!isClosed && request == _request) {
        emit(
          VehicleState(
            status: VehicleStatus.loaded,
            vehicles: vehicles,
            message: error is VehicleException
                ? error.message
                : 'Daftar belum dapat diperbarui. Muat ulang untuk memastikan hasil penghapusan.',
          ),
        );
      }
    }
  }
}

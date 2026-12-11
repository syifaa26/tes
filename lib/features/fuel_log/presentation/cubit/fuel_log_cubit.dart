import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import '../../../vehicle/data/vehicle.dart';
import '../../../vehicle/data/vehicle_repository.dart';
import '../../data/fuel_log.dart';
import '../../data/fuel_log_repository.dart';

class FuelLogState {
  const FuelLogState({
    required this.month,
    this.vehicleId,
    this.vehicles = const [],
    this.page = const FuelLogPage([], 0, 0, 0),
    this.loading = false,
    this.deleting = false,
    this.error,
  });
  final DateTime month;
  final int? vehicleId;
  final List<Vehicle> vehicles;
  final FuelLogPage page;
  final bool loading, deleting;
  final String? error;
}

class FuelLogCubit extends Cubit<FuelLogState> {
  FuelLogCubit(this._logs, this._vehicles)
    : super(
        FuelLogState(
          month: DateTime(DateTime.now().year, DateTime.now().month),
        ),
      ) {
    _changes = _logs.changes.listen((_) => load());
  }
  late final StreamSubscription<void> _changes;
  @override
  Future<void> close() async {
    await _changes.cancel();
    await super.close();
  }

  final FuelLogRepository _logs;
  final VehicleRepository _vehicles;
  int _request = 0;

  Future<void> load({
    DateTime? month,
    int? vehicleId,
    bool changeVehicle = false,
  }) async {
    final request = ++_request;
    final targetMonth = month ?? state.month;
    var targetVehicle = changeVehicle ? vehicleId : state.vehicleId;
    var vehicles = state.vehicles;
    emit(
      FuelLogState(
        month: targetMonth,
        vehicleId: targetVehicle,
        vehicles: state.vehicles,
        loading: true,
      ),
    );
    try {
      vehicles = await _vehicles.list();
      if (!vehicles.any((v) => v.id == targetVehicle)) targetVehicle = null;
      final page = await _logs.list(targetMonth, vehicleId: targetVehicle);
      if (!isClosed && request == _request) {
        emit(
          FuelLogState(
            month: targetMonth,
            vehicleId: targetVehicle,
            vehicles: vehicles,
            page: page,
          ),
        );
      }
    } catch (_) {
      if (!isClosed && request == _request) {
        emit(
          FuelLogState(
            month: targetMonth,
            vehicleId: targetVehicle,
            vehicles: vehicles,
            error: 'Riwayat gagal dimuat dari perangkat. Coba lagi.',
          ),
        );
      }
    }
  }

  Future<void> delete(int id) async {
    if (state.loading || state.deleting) return;
    emit(
      FuelLogState(
        month: state.month,
        vehicleId: state.vehicleId,
        vehicles: state.vehicles,
        page: state.page,
        deleting: true,
      ),
    );
    try {
      await _logs.delete(id);
      if (!isClosed) await load();
    } catch (error) {
      if (!isClosed) {
        emit(
          FuelLogState(
            month: state.month,
            vehicleId: state.vehicleId,
            vehicles: state.vehicles,
            page: state.page,
            error: error is FuelLogException
                ? error.message
                : 'Catatan gagal dihapus. Coba lagi.',
          ),
        );
      }
    }
  }
}

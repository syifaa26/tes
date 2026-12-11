import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../vehicle/data/vehicle.dart';
import '../../../vehicle/data/vehicle_repository.dart';
import '../../data/fuel_log.dart';
import '../../data/fuel_log_repository.dart';

class FuelLogFormState {
  const FuelLogFormState({
    this.vehicles = const [],
    this.stations = const [],
    this.loading = false,
    this.saving = false,
    this.saved = false,
    this.error,
  });
  final List<Vehicle> vehicles;
  final List<FuelStationOption> stations;
  final bool loading, saving, saved;
  final String? error;
}

class FuelLogFormCubit extends Cubit<FuelLogFormState> {
  FuelLogFormCubit(this._logs, this._vehicles)
    : super(const FuelLogFormState());
  final FuelLogRepository _logs;
  final VehicleRepository _vehicles;

  Future<void> loadVehicles() async {
    if (state.loading || state.saving) return;
    emit(FuelLogFormState(vehicles: state.vehicles, loading: true));
    try {
      final vehicles = await _vehicles.list();
      final stations = await _logs.stations();
      if (!isClosed) {
        emit(FuelLogFormState(vehicles: vehicles, stations: stations));
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          const FuelLogFormState(error: 'Kendaraan gagal dimuat. Coba lagi.'),
        );
      }
    }
  }

  Future<void> save(FuelLogInput input, {int? id}) async {
    if (state.loading || state.saving || state.saved) return;
    emit(
      FuelLogFormState(
        vehicles: state.vehicles,
        stations: state.stations,
        saving: true,
      ),
    );
    try {
      await _logs.save(input, id: id);
      if (!isClosed) {
        emit(FuelLogFormState(vehicles: state.vehicles, saved: true));
      }
    } catch (error) {
      if (!isClosed) {
        emit(
          FuelLogFormState(
            vehicles: state.vehicles,
            stations: state.stations,
            error: error is FuelLogException
                ? error.message
                : 'Pengisian gagal disimpan di perangkat. Input tetap tersedia, coba lagi.',
          ),
        );
      }
    }
  }
}

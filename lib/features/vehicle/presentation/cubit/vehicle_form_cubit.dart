import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/vehicle_repository.dart';

class VehicleFormState {
  const VehicleFormState({this.saving = false, this.saved = false, this.error});
  final bool saving;
  final bool saved;
  final String? error;
}

class VehicleFormCubit extends Cubit<VehicleFormState> {
  VehicleFormCubit(this._repository) : super(const VehicleFormState());
  final VehicleRepository _repository;

  Future<void> save({
    int? id,
    required String plateNumber,
    required String vehicleType,
    String? nickname,
  }) async {
    if (state.saving || state.saved) return;
    emit(const VehicleFormState(saving: true));
    try {
      await _repository.save(
        id: id,
        plateNumber: plateNumber,
        vehicleType: vehicleType,
        nickname: nickname,
      );
      if (!isClosed) emit(const VehicleFormState(saved: true));
    } catch (error) {
      if (!isClosed) {
        emit(
          VehicleFormState(
            error: error is VehicleException
                ? error.message
                : 'Kendaraan gagal disimpan di perangkat. Input tetap tersedia, coba lagi.',
          ),
        );
      }
    }
  }
}

import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_fuel/features/fuel_log/data/fuel_log.dart';
import 'package:q_fuel/features/fuel_log/presentation/cubit/fuel_log_cubit.dart';
import 'fuel_log_test_support.dart';

class _DelayedLogs extends TestFuelLogs {
  final requests = <int, Completer<FuelLogPage>>{};
  @override
  Future<FuelLogPage> list(DateTime month, {int? vehicleId}) async {
    if (this.fail) throw StateError('Penyimpanan tidak tersedia');
    return (requests[month.month] = Completer<FuelLogPage>()).future;
  }
}

void main() {
  test('filter terbaru tidak ditimpa respons bulan lama', () async {
    final logs = _DelayedLogs();
    final cubit = FuelLogCubit(logs, TestVehicles());
    final old = cubit.load(month: DateTime(2026, 10));
    await Future<void>.delayed(Duration.zero);
    final latest = cubit.load(month: DateTime(2026, 11));
    await Future<void>.delayed(Duration.zero);
    logs.requests[11]!.complete(const FuelLogPage([], 20000, 2, 2));
    await latest;
    logs.requests[10]!.complete(const FuelLogPage([], 10000, 1, 1));
    await old;
    expect(cubit.state.month.month, 11);
    expect(cubit.state.page.cost, 20000);
    await cubit.close();
  });

  test(
    'gagal muat mempertahankan pilihan kendaraan dan dapat dicoba kembali',
    () async {
      final logs = _DelayedLogs();
      final vehicles = TestVehicles();
      await vehicles.save(plateNumber: 'KT 1234 AB', vehicleType: 'car');
      final cubit = FuelLogCubit(logs, vehicles);
      final first = cubit.load(
        month: DateTime(2026, 11),
        vehicleId: 1,
        changeVehicle: true,
      );
      await Future<void>.delayed(Duration.zero);
      logs.requests[11]!.complete(const FuelLogPage([], 0, 0, 0));
      await first;
      logs.fail = true;
      await cubit.load();
      expect(cubit.state.error, isNotNull);
      expect(cubit.state.vehicleId, 1);
      expect(cubit.state.vehicles.single.id, 1);
      logs.fail = false;
      final retry = cubit.load();
      await Future<void>.delayed(Duration.zero);
      logs.requests[11]!.complete(const FuelLogPage([], 0, 0, 0));
      await retry;
      expect(cubit.state.error, isNull);
      await cubit.close();
    },
  );
}

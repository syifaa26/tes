import 'package:flutter/material.dart';
import '../../../../core/widgets/qfuel_empty_state.dart';

class VehicleEmptyView extends StatelessWidget {
  final VoidCallback onAddVehicle;

  const VehicleEmptyView({super.key, required this.onAddVehicle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: QFuelEmptyState(
        title: 'Belum Ada Kendaraan',
        message: 'Tambahkan kendaraan untuk mulai mencatat pengisian BBM.',
        icon: Icons.directions_car_filled_outlined,
        actionLabel: 'Tambah Kendaraan Sekarang',
        onAction: onAddVehicle,
      ),
    );
  }
}

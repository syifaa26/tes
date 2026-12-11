import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/qfuel_about_button.dart';
import '../../../../core/widgets/qfuel_error_state.dart';
import '../../../../core/widgets/qfuel_shimmer.dart';

import '../../data/vehicle.dart';
import '../../data/vehicle_repository.dart';
import '../cubit/vehicle_cubit.dart';
import '../widgets/license_plate_card.dart';
import '../widgets/vehicle_empty_view.dart';

class VehicleListScreen extends StatelessWidget {
  const VehicleListScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        VehicleCubit(context.read<VehicleRepository>())..load(),
    child: const _VehicleListView(),
  );
}

class _VehicleListView extends StatelessWidget {
  const _VehicleListView();

  Future<void> _openForm(BuildContext context, [Vehicle? vehicle]) async {
    final changed = await context.pushNamed<bool>(
      AppRouteNames.vehicleAdd,
      extra: vehicle,
    );
    if (context.mounted && changed == true) {
      await context.read<VehicleCubit>().load();
    }
  }

  Future<void> _delete(BuildContext context, Vehicle vehicle) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kendaraan'),
        content: Text('Yakin ingin menghapus ${vehicle.plateNumber}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (context.mounted && confirmed == true) {
      await context.read<VehicleCubit>().delete(vehicle.id);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<VehicleCubit, VehicleState>(
        listener: (context, state) {
          if (state.message != null && state.status == VehicleStatus.loaded) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message!)));
          }
        },
        builder: (context, state) => Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Kelola Kendaraan'),
            actions: [
              const QFuelAboutButton(),
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Muat ulang kendaraan',
                onPressed: state.busy
                    ? null
                    : context.read<VehicleCubit>().load,
              ),
              IconButton(
                icon: const Icon(Icons.add_rounded),
                tooltip: 'Tambah Kendaraan',
                onPressed: state.busy ? null : () => _openForm(context),
              ),
            ],
          ),
          body: switch (state.status) {
            VehicleStatus.loading => const Center(
              child: QFuelShimmerBox(width: double.infinity, height: 120),
            ),
            VehicleStatus.error => Center(
              child: QFuelErrorState(
                title: 'Gagal Memuat Kendaraan',
                message: state.message!,
                onRetry: context.read<VehicleCubit>().load,
              ),
            ),
            VehicleStatus.loaded =>
              state.vehicles.isEmpty
                  ? VehicleEmptyView(onAddVehicle: () => _openForm(context))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: state.vehicles.length,
                      itemBuilder: (context, index) {
                        final vehicle = state.vehicles[index];
                        return LicensePlateCard(
                          plateNumber: vehicle.plateNumber,
                          vehicleType: vehicle.vehicleType,
                          nickname: vehicle.nickname,
                          onEdit: state.busy
                              ? null
                              : () => _openForm(context, vehicle),
                          onDelete: state.busy
                              ? null
                              : () => _delete(context, vehicle),
                        );
                      },
                    ),
          },
        ),
      );
}

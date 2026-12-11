import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/qfuel_about_button.dart';
import '../../../vehicle/data/vehicle_repository.dart';
import '../../data/fuel_log.dart';
import '../../data/fuel_log_formatter.dart';
import '../../data/fuel_log_repository.dart';
import '../cubit/fuel_log_cubit.dart';
import '../widgets/fuel_log_card.dart';
import '../widgets/fuel_log_filters.dart';

class FuelLogListScreen extends StatelessWidget {
  const FuelLogListScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => FuelLogCubit(
      context.read<FuelLogRepository>(),
      context.read<VehicleRepository>(),
    )..load(),
    child: const _ListView(),
  );
}

class _ListView extends StatefulWidget {
  const _ListView();
  @override
  State<_ListView> createState() => _ListViewState();
}

class _ListViewState extends State<_ListView> {
  GoRouteInformationProvider? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = GoRouter.of(context).routeInformationProvider;
    if (_route != route) {
      _route?.removeListener(_routeChanged);
      _route = route..addListener(_routeChanged);
    }
  }

  void _routeChanged() {
    if (mounted && _route?.value.uri.path == '/fuel-logs') {
      context.read<FuelLogCubit>().load();
    }
  }

  @override
  void dispose() {
    _route?.removeListener(_routeChanged);
    super.dispose();
  }

  Future<void> _form([FuelLog? log]) async {
    final saved = await context.pushNamed<bool>(
      AppRouteNames.fuelLogAdd,
      extra: log,
    );
    if (mounted && saved == true) await context.read<FuelLogCubit>().load();
  }

  Future<void> _delete(FuelLog log) async {
    final cubit = context.read<FuelLogCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus catatan pengisian?'),
        content: Text(
          '${log.filledOn} · ${log.plateNumber}\n${FuelLogFormatter.rupiah(log.totalCostRupiah)}\nData yang dihapus tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) await cubit.delete(log.id);
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<FuelLogCubit, FuelLogState>(
    builder: (context, state) {
      final cubit = context.read<FuelLogCubit>();
      final busy = state.loading || state.deleting;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Catatan BBM'),
          actions: [
            IconButton(
              tooltip: 'Muat ulang catatan',
              onPressed: busy ? null : () => cubit.load(),
              icon: const Icon(Icons.refresh),
            ),
            const QFuelAboutButton(),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: busy ? null : () => _form(),
          icon: const Icon(Icons.add),
          label: const Text('Catat Pengisian'),
        ),
        body: RefreshIndicator(
          onRefresh: () => cubit.load(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              FuelLogFilters(
                state: state,
                onMonth: (month) => cubit.load(month: month),
                onVehicle: (id) =>
                    cubit.load(vehicleId: id, changeVehicle: true),
              ),
              const Padding(padding: EdgeInsets.only(bottom: 16)),
              if (busy) const LinearProgressIndicator(),
              if (state.error != null) ...[
                Text(
                  state.error!,
                  style: const TextStyle(color: AppColors.statusCritical),
                ),
                TextButton(
                  onPressed: busy ? null : () => cubit.load(),
                  child: const Text('Coba lagi'),
                ),
              ],
              if (!state.loading &&
                  (state.error == null || state.page.logs.isNotEmpty)) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Ringkasan bulan terpilih',
                          style: AppTypography.headingSmall,
                        ),
                        const Padding(padding: EdgeInsets.only(bottom: 8)),
                        Text(
                          'Biaya: ${FuelLogFormatter.rupiah(state.page.cost)}',
                        ),
                        Text(
                          'Volume: ${FuelLogFormatter.liters(state.page.liters)} liter',
                        ),
                        Text('Pengisian: ${state.page.count} kali'),
                      ],
                    ),
                  ),
                ),
                if (state.page.logs.isEmpty && state.error == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      'Belum ada catatan pada filter ini.\nTekan Catat Pengisian untuk menambahkan.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ...state.page.logs.map(
                  (log) => FuelLogCard(
                    log: log,
                    onEdit: busy ? null : () => _form(log),
                    onDelete: busy ? null : () => _delete(log),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

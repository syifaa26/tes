import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/services/station_actions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/qfuel_empty_state.dart';
import '../../data/station_repository.dart';
import '../cubit/station_cubit.dart';
import '../widgets/station_header_card.dart';
import '../widgets/station_detail_actions.dart';

class StationDetailScreen extends StatelessWidget {
  const StationDetailScreen({super.key, required this.stationId});
  final String stationId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => StationCubit(
      context.read<StationRepository>(),
      context.read<LocationService>(),
      context.read<StationActions>(),
    )..load(),
    child: _DetailView(id: stationId),
  );
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.id});
  final String id;
  @override
  Widget build(BuildContext context) => BlocBuilder<StationCubit, StationState>(
    builder: (context, state) {
      final found = state.stations.where((s) => s.id == id);
      final station = found.isEmpty ? null : found.first;
      return Scaffold(
        appBar: AppBar(title: const Text('Detail SPBU')),
        body: state.loading && station == null
            ? const Center(child: CircularProgressIndicator())
            : station == null
            ? QFuelEmptyState(
                title: state.error == null
                    ? 'SPBU tidak ditemukan'
                    : 'Katalog gagal dimuat',
                message:
                    state.error ?? 'Kembali ke daftar untuk memilih SPBU lain.',
                actionLabel: state.error == null ? null : 'Coba lagi',
                onAction: state.error == null
                    ? null
                    : context.read<StationCubit>().load,
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  StationHeaderCard(
                    name: station.name,
                    code: station.code ?? 'Kode belum tercatat',
                    address: station.address,
                  ),
                  const Padding(padding: EdgeInsets.only(bottom: 16)),
                  StationDetailActions(
                    station: station,
                    cubit: context.read<StationCubit>(),
                    savingFavorite: state.savingFavorite,
                  ),
                  if (state.error != null)
                    Text(
                      state.error!,
                      style: const TextStyle(color: AppColors.statusCritical),
                    ),
                  const Padding(padding: EdgeInsets.only(bottom: 16)),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Informasi lokasi',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const Padding(padding: EdgeInsets.only(bottom: 14)),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.location_city_outlined,
                                color: AppColors.secondaryTeal,
                                size: 20,
                              ),
                              const Padding(
                                padding: EdgeInsets.only(right: 12),
                              ),
                              Expanded(child: Text(station.city)),
                            ],
                          ),
                          const Padding(padding: EdgeInsets.only(bottom: 12)),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.my_location,
                                color: AppColors.secondaryTeal,
                                size: 20,
                              ),
                              const Padding(
                                padding: EdgeInsets.only(right: 12),
                              ),
                              Expanded(
                                child: SelectableText(
                                  '${station.latitude}, ${station.longitude}',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      );
    },
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_route_names.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/services/station_actions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/qfuel_about_button.dart';
import '../widgets/station_search_header.dart';
import '../../data/station_distance.dart';
import '../../data/station_repository.dart';
import '../cubit/station_cubit.dart';
import '../widgets/station_card.dart';
import '../widgets/station_location_panel.dart';

class StationListScreen extends StatelessWidget {
  const StationListScreen({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => StationCubit(
      context.read<StationRepository>(),
      context.read<LocationService>(),
      context.read<StationActions>(),
    )..load(),
    child: const _StationList(),
  );
}

class _StationList extends StatefulWidget {
  const _StationList();
  @override
  State<_StationList> createState() => _StationListState();
}

class _StationListState extends State<_StationList> {
  final _search = TextEditingController();
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<StationCubit, StationState>(
    builder: (context, state) {
      final cubit = context.read<StationCubit>();
      final visible = state.visible;
      return Scaffold(
        appBar: AppBar(
          title: const Text('SPBU'),
          actions: const [QFuelAboutButton()],
        ),
        body: RefreshIndicator(
          onRefresh: cubit.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              StationSearchHeader(controller: _search, onChanged: cubit.search),
              const Padding(padding: EdgeInsets.only(bottom: 16)),
              StationLocationPanel(state: state, cubit: cubit),
              const Padding(padding: EdgeInsets.only(bottom: 12)),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilterChip(
                    avatar: Icon(
                      state.onlyFavorites
                          ? Icons.favorite
                          : Icons.favorite_border,
                      size: 18,
                    ),
                    label: const Text('Favorit saja'),
                    selected: state.onlyFavorites,
                    onSelected: cubit.favorites,
                  ),
                  Text(
                    '${visible.length} lokasi',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
              const Padding(padding: EdgeInsets.only(bottom: 12)),
              Text(
                'Daftar SPBU',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Padding(padding: EdgeInsets.only(bottom: 8)),
              if (state.loading || state.locating)
                const LinearProgressIndicator(),
              if (state.error != null) ...[
                Text(state.error!),
                TextButton(
                  onPressed: cubit.load,
                  child: const Text('Coba lagi'),
                ),
              ],
              if (!state.loading && visible.isEmpty && state.error == null) ...[
                const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 40,
                        color: AppColors.textMuted,
                      ),
                      Padding(padding: EdgeInsets.only(bottom: 8)),
                      Text('SPBU Tidak Ditemukan'),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    _search.clear();
                    cubit.search('');
                    cubit.favorites(false);
                  },
                  child: const Text('Hapus filter'),
                ),
              ],
              ...visible.map(
                (station) => StationCard(
                  station: station,
                  onFavorite: state.savingFavorite
                      ? null
                      : () => cubit.favorite(station),
                  distance: state.point == null
                      ? null
                      : StationDistance.kilometers(state.point!, station),
                  onTap: () => context.pushNamed(
                    AppRouteNames.stationDetail,
                    pathParameters: {'id': station.id},
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

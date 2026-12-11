import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_route_names.dart';
import '../../../fuel_log/data/fuel_log.dart';
import '../../data/station.dart';
import '../cubit/station_cubit.dart';

class StationDetailActions extends StatefulWidget {
  const StationDetailActions({
    super.key,
    required this.station,
    required this.cubit,
    required this.savingFavorite,
  });
  final Station station;
  final StationCubit cubit;
  final bool savingFavorite;
  @override
  State<StationDetailActions> createState() => _StationDetailActionsState();
}

class _StationDetailActionsState extends State<StationDetailActions> {
  bool _navigating = false;
  void _message(String text) {
    if (mounted) {
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(text)));
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.spaceAround,
    children: [
      Row(children: [
        FilledButton.icon(
        onPressed: _navigating
            ? null
            : () async {
                setState(() => _navigating = true);
                final opened = await widget.cubit.navigate(widget.station);
                if (!mounted) return;
                setState(() => _navigating = false);
                if (!opened) {
                  _message(
                    'Navigasi gagal dibuka. Salin alamat/koordinat dan buka aplikasi peta secara manual.',
                  );
                }
              },
        icon: const Icon(Icons.directions_rounded),
        label: Text(_navigating ? 'Membuka peta…' : 'Buka navigasi'),
      ),
      const Padding(padding: EdgeInsets.only(bottom: 8)),
      OutlinedButton.icon(
        onPressed: () {
          ScaffoldMessenger.of(context).clearSnackBars();
          context.pushNamed(
            AppRouteNames.fuelLogAdd,
            extra: FuelStationOption(widget.station.id, widget.station.name),
          );
        },
        icon: const Icon(Icons.receipt_long),
        label: const Text('Catat Pengisian'),
      ),

      ]),
      
      Row(children: [
      const Padding(padding: EdgeInsets.only(bottom: 4)),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 4,
        children: [
          TextButton.icon(
            onPressed: widget.savingFavorite
                ? null
                : () => widget.cubit.favorite(widget.station),
            icon: Icon(
              widget.station.favorite ? Icons.favorite : Icons.favorite_border,
            ),
            label: Text(
              widget.station.favorite ? 'Hapus favorit' : 'Tambah favorit',
            ),
          ),
          TextButton.icon(
            onPressed: () async {
              final copied = await widget.cubit.copyStation(widget.station);
              _message(
                copied
                    ? 'Alamat dan koordinat disalin.'
                    : 'Alamat gagal disalin. Coba lagi.',
              );
            },
            icon: const Icon(Icons.copy),
            label: const Text('Salin lokasi'),
          ),
        ],
      ),
      const Text(
        'Navigasi membuka aplikasi peta eksternal.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 12),
      ),
      ]),
      
    ],
  );
}

import 'package:flutter/material.dart';
import '../../../../core/services/location_service.dart';
import '../../data/station_catalog.dart';
import '../cubit/station_cubit.dart';

class StationLocationPanel extends StatelessWidget {
  const StationLocationPanel({
    super.key,
    required this.state,
    required this.cubit,
  });
  final StationState state;
  final StationCubit cubit;
  @override
  Widget build(BuildContext context) {
    final message = switch (state.issue) {
      LocationIssue.denied =>
        'Izin lokasi ditolak. Daftar dan favorit tetap dapat digunakan.',
      LocationIssue.permanent =>
        'Izin lokasi diblokir. Aktifkan melalui pengaturan aplikasi.',
      LocationIssue.disabled =>
        'GPS/lokasi perangkat mati. Aktifkan melalui pengaturan lokasi.',
      LocationIssue.timeout =>
        'Pembacaan lokasi melewati batas waktu. Coba lagi.',
      LocationIssue.unavailable =>
        'Lokasi belum tersedia. Coba lagi; pencarian tetap dapat digunakan.',
      null =>
        state.point == null
            ? 'Lokasi hanya diminta saat Anda menekan SPBU Terdekat.'
            : 'Urutan berdasarkan jarak garis lurus, bukan jarak jalan atau waktu tempuh.',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: state.locating ? null : cubit.nearest,
          icon: const Icon(Icons.my_location),
          label: Text(
            state.locating ? 'Memuat SPBU sekitar…' : 'SPBU Terdekat',
          ),
        ),
        if (state.issue != null || state.point != null) ...[
          const Padding(padding: EdgeInsets.only(bottom: 8)),
          Text(message, style: Theme.of(context).textTheme.bodySmall),
        ],
        if (state.outsideCoverage)
          const Text(
            'Belum ditemukan SPBU dalam radius ${StationCatalog.coverageWarningKm} km dari posisi GPS Anda saat ini.',
          ),
        if ([
          LocationIssue.denied,
          LocationIssue.permanent,
          LocationIssue.disabled,
        ].contains(state.issue))
          TextButton(
            onPressed: () async {
              final opened = await cubit.openSettings();
              if (context.mounted && !opened) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Pengaturan tidak dapat dibuka. Buka pengaturan perangkat secara manual.',
                    ),
                  ),
                );
              }
            },
            child: const Text('Buka pengaturan'),
          ),
      ],
    );
  }
}

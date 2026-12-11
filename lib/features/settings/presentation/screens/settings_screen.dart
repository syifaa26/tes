import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_route_names.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_typography.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Informasi aplikasi')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(AppConstants.appName, style: AppTypography.headingLarge),
          const Padding(padding: EdgeInsets.only(bottom: 8)),
          Text('SPBU dan catatan BBM pribadi', style: AppTypography.bodyLarge),
          const Padding(padding: EdgeInsets.only(bottom: 24)),
          Text('Versi pengembangan', style: AppTypography.headingSmall),
          const Padding(padding: EdgeInsets.only(bottom: 8)),
          const Text(
            'Katalog awal Balikpapan memuat dua lokasi dari OpenStreetMap melalui PetaBBM. '
            'Sumber daring sudah diperiksa; belum verifikasi lapangan dan belum mencakup seluruh SPBU. '
            'Kendaraan dan catatan pengisian disimpan secara lokal di perangkat. '
            'Aplikasi tidak berafiliasi dengan operator SPBU.',
          ),
          const Padding(padding: EdgeInsets.only(bottom: 24)),
          Text('Privasi', style: AppTypography.headingSmall),
          const Padding(padding: EdgeInsets.only(bottom: 8)),
          const Text(
            'Aplikasi dapat dibuka tanpa akun. Versi ini tidak melakukan '
            'sinkronisasi data atau mengambil lokasi secara otomatis. '
            'Data kendaraan dan catatan pengisian tersimpan di database lokal perangkat. '
            'Posisi hanya dibaca saat SPBU Terdekat ditekan dan tidak disimpan. '
            'Navigasi mengirim tujuan SPBU ke aplikasi peta eksternal.',
          ),
          OutlinedButton.icon(
            onPressed: () => context.pushNamed(AppRouteNames.privacy),
            icon: const Icon(Icons.privacy_tip_outlined),
            label: const Text('Kebijakan Privasi'),
          ),
          const Padding(padding: EdgeInsets.only(bottom: 24)),
          Text('Data pribadi', style: AppTypography.headingSmall),
          OutlinedButton.icon(
            onPressed: () => context.pushNamed(AppRouteNames.dataManagement),
            icon: const Icon(Icons.backup_outlined),
            label: const Text('Cadangan dan data pribadi'),
          ),
          const Padding(padding: EdgeInsets.only(bottom: 24)),
          Text('Aset dan lisensi', style: AppTypography.headingSmall),
          const Padding(padding: EdgeInsets.only(bottom: 8)),
          const Text(
            'Logo Q-Fuel adalah karya pemilik proyek. Ikon antarmuka berasal '
            'dari Google Material Icons melalui Flutter. Font menggunakan '
            'Roboto lokal dan monospace sistem.',
          ),
          const Padding(padding: EdgeInsets.only(bottom: 16)),
          OutlinedButton.icon(
            icon: const Icon(Icons.article_outlined),
            label: const Text('Lihat lisensi'),
            onPressed: () => showLicensePage(
              context: context,
              applicationName: AppConstants.appName,
              applicationVersion: AppConstants.appVersion,
              applicationLegalese: 'Logo Q-Fuel: karya pemilik proyek.',
            ),
          ),
          const Padding(padding: EdgeInsets.only(bottom: 8)),
          Text(
            'Versi ${AppConstants.appVersion}',
            style: AppTypography.bodySmall,
          ),
        ],
      ),
    );
  }
}

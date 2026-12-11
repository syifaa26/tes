import 'package:flutter/material.dart';
import '../../data/backup_document.dart';

class DataConfirmationDialog extends StatelessWidget {
  const DataConfirmationDialog({super.key, required this.counts, this.preview});
  final DataCounts counts;
  final BackupPreview? preview;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      preview == null
          ? 'Hapus semua data pribadi?'
          : 'Ganti data dengan cadangan?',
    ),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            preview == null
                ? 'Data yang akan dihapus:'
                : 'Isi cadangan yang akan dipulihkan:',
          ),
          Text(
            '${counts.vehicles} kendaraan\n${counts.logs} pengisian\n${counts.favorites} favorit',
          ),
          const Padding(padding: EdgeInsets.only(bottom: 12)),
          Text(
            preview == null
                ? 'Data yang dihapus tidak dapat dikembalikan tanpa cadangan.'
                : 'Seluruh kendaraan, catatan pengisian dan favorit saat ini akan diganti, termasuk jika cadangan kosong.',
          ),
          if (preview != null && preview!.unknownStations > 0)
            Text(
              '${preview!.unknownStations} referensi SPBU tidak dikenal akan dilepas; nama SPBU pada catatan tetap disimpan.',
            ),
          if (preview != null && preview!.unknownFavorites > 0)
            Text(
              '${preview!.unknownFavorites} favorit tidak dikenal akan dilewati.',
            ),
          const Padding(padding: EdgeInsets.only(bottom: 12)),
          const Text('Katalog SPBU tetap dipertahankan.'),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Batal'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context, true),
        child: Text(preview == null ? 'Hapus Data Pribadi' : 'Ganti Data'),
      ),
    ],
  );
}

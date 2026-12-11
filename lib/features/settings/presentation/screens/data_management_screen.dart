import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/backup_file_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/backup_repository.dart';
import '../cubit/backup_cubit.dart';
import '../widgets/data_confirmation_dialog.dart';

class DataManagementScreen extends StatelessWidget {
  const DataManagementScreen({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => BackupCubit(
      context.read<BackupRepository>(),
      context.read<BackupFileService>(),
    ),
    child: const _DataView(),
  );
}

class _DataView extends StatelessWidget {
  const _DataView();
  Future<void> _import(BuildContext context) async {
    final cubit = context.read<BackupCubit>();
    final preview = await cubit.prepareImport();
    if (!context.mounted || preview == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => DataConfirmationDialog(
        counts: preview.document.counts,
        preview: preview,
      ),
    );
    if (!context.mounted) return;
    if (confirmed == true) {
      await cubit.confirmImport(preview);
    } else {
      cubit.cancelPreview();
    }
  }

  Future<void> _clear(BuildContext context) async {
    final cubit = context.read<BackupCubit>();
    final counts = await cubit.prepareClear();
    if (!context.mounted || counts == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => DataConfirmationDialog(counts: counts),
    );
    if (!context.mounted) return;
    if (confirmed == true) {
      await cubit.confirmClear(counts);
    } else {
      cubit.cancelPreview();
    }
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<BackupCubit, BackupState>(
    builder: (context, state) => PopScope(
      canPop: !state.busy,
      child: Scaffold(
        appBar: AppBar(title: const Text('Cadangan dan data pribadi')),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('Cadangan data', style: AppTypography.headingMedium),
            const Padding(padding: EdgeInsets.only(bottom: 8)),
            const Text(
              'Simpan kendaraan, catatan BBM dan favorit sebagai berkas JSON. '
              'Berkas tidak menyertakan posisi pengguna atau isi katalog SPBU. '
              'Berkas JSON tidak dienkripsi; lokasi penyimpanan mengikuti pilihan Anda.',
            ),
            const Padding(padding: EdgeInsets.only(bottom: 16)),
            if (state.busy) const LinearProgressIndicator(),
            OutlinedButton.icon(
              onPressed: state.locked
                  ? null
                  : context.read<BackupCubit>().export,
              icon: const Icon(Icons.file_download_outlined),
              label: const Text('Ekspor Cadangan'),
            ),
            OutlinedButton.icon(
              onPressed: state.locked ? null : () => _import(context),
              icon: const Icon(Icons.file_upload_outlined),
              label: const Text('Impor Cadangan'),
            ),
            const Text(
              'Pilih cadangan Q-Fuel berformat JSON, maksimal 8 MB. '
              'Impor mengganti seluruh data pribadi setelah Anda memeriksa ringkasan dan mengonfirmasi.',
            ),
            const Padding(padding: EdgeInsets.only(bottom: 32)),
            Text('Hapus data pribadi', style: AppTypography.headingMedium),
            const Padding(padding: EdgeInsets.only(bottom: 8)),
            const Text(
              'Hapus seluruh kendaraan, catatan BBM dan favorit dari aplikasi. '
              'Katalog SPBU serta berkas cadangan di luar aplikasi tetap tersedia.',
            ),
            OutlinedButton.icon(
              onPressed: state.locked ? null : () => _clear(context),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Hapus Semua Data Pribadi'),
            ),
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  state.error!,
                  style: const TextStyle(color: AppColors.statusCritical),
                ),
              ),
            if (state.message != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(state.message!),
              ),
          ],
        ),
      ),
    ),
  );
}

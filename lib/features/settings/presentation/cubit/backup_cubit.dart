import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/backup_file_service.dart';
import '../../data/backup_document.dart';
import '../../data/backup_repository.dart';

class BackupState {
  const BackupState({
    this.busy = false,
    this.importPreview,
    this.clearPreview,
    this.message,
    this.error,
  });
  final bool busy;
  final BackupPreview? importPreview;
  final DataCounts? clearPreview;
  final String? message, error;
  bool get locked => busy || importPreview != null || clearPreview != null;
}

class BackupCubit extends Cubit<BackupState> {
  BackupCubit(this.repository, this.files) : super(const BackupState());
  final BackupRepository repository;
  final BackupFileService files;

  void _error(Object error, String fallback) {
    if (!isClosed) {
      emit(
        BackupState(error: error is BackupException ? error.message : fallback),
      );
    }
  }

  void cancelPreview() {
    if (!state.busy) {
      emit(
        const BackupState(message: 'Dibatalkan. Data pribadi tetap tersedia.'),
      );
    }
  }

  Future<void> export() async {
    if (state.locked) return;
    emit(const BackupState(busy: true));
    try {
      final json = await repository.exportJson();
      if (isClosed) return;
      final saved = await files.save(json);
      if (!isClosed) {
        emit(
          BackupState(
            message: saved
                ? 'Cadangan berhasil disimpan.'
                : 'Ekspor dibatalkan.',
          ),
        );
      }
    } catch (error) {
      _error(error, 'Cadangan gagal disimpan. Coba lagi.');
    }
  }

  Future<BackupPreview?> prepareImport() async {
    if (state.locked) return null;
    emit(const BackupState(busy: true));
    try {
      final json = await files.pick();
      if (isClosed) return null;
      if (json == null) {
        emit(const BackupState(message: 'Pemilihan cadangan dibatalkan.'));
        return null;
      }
      final preview = await repository.preview(json);
      if (isClosed) return null;
      emit(BackupState(importPreview: preview));
      return preview;
    } catch (error) {
      _error(error, 'Cadangan gagal dibaca. Data pribadi belum diubah.');
      return null;
    }
  }

  Future<void> confirmImport(BackupPreview preview) async {
    if (state.busy || !identical(state.importPreview, preview)) return;
    emit(const BackupState(busy: true));
    try {
      final applied = await repository.restore(preview);
      final counts = applied.document.counts;
      if (!isClosed) {
        emit(
          BackupState(
            message:
                'Impor berhasil: ${counts.vehicles} kendaraan, '
                '${counts.logs} pengisian, ${counts.favorites - applied.unknownFavorites} favorit. '
                '${applied.unknownStations} referensi SPBU dilepas; ${applied.unknownFavorites} favorit tidak dikenal dilewati.',
          ),
        );
      }
    } catch (error) {
      _error(error, 'Impor gagal. Data pribadi lama dipertahankan.');
    }
  }

  Future<DataCounts?> prepareClear() async {
    if (state.locked) return null;
    emit(const BackupState(busy: true));
    try {
      final counts = await repository.counts();
      if (isClosed) return null;
      emit(BackupState(clearPreview: counts));
      return counts;
    } catch (error) {
      _error(error, 'Jumlah data gagal dimuat. Coba lagi.');
      return null;
    }
  }

  Future<void> confirmClear(DataCounts counts) async {
    if (state.busy || !identical(state.clearPreview, counts)) return;
    emit(const BackupState(busy: true));
    try {
      await repository.clearPersonal();
      if (!isClosed) {
        emit(
          const BackupState(
            message: 'Data pribadi telah dihapus. Katalog SPBU tetap tersedia.',
          ),
        );
      }
    } catch (error) {
      _error(error, 'Data pribadi gagal dihapus. Coba lagi.');
    }
  }
}

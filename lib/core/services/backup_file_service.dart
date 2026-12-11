import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import '../../features/settings/data/backup_codec.dart';
import '../../features/settings/data/backup_document.dart';

class BackupFileService {
  BackupFileService({FilePicker? picker, bool? saveHandledByPicker})
    : _picker = picker ?? FilePicker.platform,
      _saveHandledByPicker =
          saveHandledByPicker ?? (Platform.isAndroid || Platform.isIOS);
  final FilePicker _picker;
  final bool _saveHandledByPicker;

  Future<bool> save(String json) async {
    final bytes = Uint8List.fromList(utf8.encode(json));
    if (bytes.length > BackupCodec.maxBytes) {
      throw const BackupException('Ukuran cadangan melebihi 8 MB.');
    }
    final path = await _picker.saveFile(
      dialogTitle: 'Simpan cadangan Q-Fuel',
      fileName: 'qfuel-backup-${DateTime.now().millisecondsSinceEpoch}.json',
      type: FileType.custom,
      allowedExtensions: ['json'],
      bytes: bytes,
    );
    if (path == null) return false;
    if (path.isEmpty) {
      throw const BackupException(
        'Tujuan penyimpanan tidak valid. Pilih kembali.',
      );
    }
    if (!_saveHandledByPicker) {
      await File(path).writeAsBytes(bytes, flush: true);
    }
    return true;
  }

  Future<String?> pick() async {
    try {
      return await _pick();
    } finally {
      await _clearCache();
    }
  }

  Future<void> _clearCache() async {
    try {
      await _picker.clearTemporaryFiles();
    } catch (_) {
      return;
    }
  }

  Future<String?> _pick() async {
    final result = await _picker.pickFiles(
      dialogTitle: 'Pilih cadangan Q-Fuel',
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: false,
      withReadStream: true,
      allowMultiple: false,
    );
    if (result == null) return null;
    final file = result.files.single;
    if (file.size > BackupCodec.maxBytes) {
      throw const BackupException('Ukuran cadangan melebihi 8 MB.');
    }
    final stream =
        file.readStream ??
        (file.bytes != null
            ? Stream.value(file.bytes!)
            : file.path != null
            ? File(file.path!).openRead()
            : null);
    if (stream == null) {
      throw const BackupException(
        'Berkas tidak dapat dibaca. Pilih berkas lain.',
      );
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in stream) {
      if (bytes.length + chunk.length > BackupCodec.maxBytes) {
        throw const BackupException('Ukuran cadangan melebihi 8 MB.');
      }
      bytes.add(chunk);
    }
    try {
      return utf8.decode(bytes.takeBytes());
    } on FormatException {
      throw const BackupException(
        'Cadangan harus berupa JSON UTF-8 yang valid.',
      );
    }
  }
}

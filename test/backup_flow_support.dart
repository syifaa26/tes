import 'dart:async';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:q_fuel/core/database/app_database.dart';
import 'package:q_fuel/core/services/backup_file_service.dart';
import 'package:q_fuel/features/settings/data/backup_codec.dart';
import 'package:q_fuel/features/settings/data/backup_document.dart';
import 'package:q_fuel/features/settings/data/backup_repository.dart';

String testBackupJson() => jsonEncode({
  'format': 'qfuel.backup',
  'version': 1,
  'exported_at': '2026-11-10T00:00:00Z',
  'vehicles': [
    {
      'id': 1,
      'plate_number': 'KT 1234 AB',
      'vehicle_type': 'car',
      'created_at': '2026-11-10T00:00:00Z',
      'updated_at': '2026-11-10T00:00:00Z',
    },
  ],
  'fuel_logs': [
    {
      'id': 1,
      'vehicle_id': 1,
      'filled_on': '2026-11-10',
      'odometer_km': 100,
      'liters': 1.5,
      'total_cost_rupiah': 15000,
      'station_id': 'asing',
      'station_name': 'SPBU Uji',
      'created_at': '2026-11-10T00:00:00Z',
      'updated_at': '2026-11-10T00:00:00Z',
    },
  ],
  'favorites': [
    {'station_id': 'asing', 'created_at': '2026-11-10T00:00:00Z'},
  ],
});

class _UnusedPicker implements FilePicker {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class TestBackupFiles extends BackupFileService {
  TestBackupFiles() : super(picker: _UnusedPicker(), saveHandledByPicker: true);
  String? selected = testBackupJson();
  bool saveResult = true;
  int picks = 0, saves = 0;
  @override
  Future<String?> pick() async {
    picks++;
    return selected;
  }

  @override
  Future<bool> save(String json) async {
    saves++;
    return saveResult;
  }
}

class TestBackupRepository extends BackupRepository {
  TestBackupRepository()
    : super(
        AppDatabase(factory: databaseFactoryFfi),
        codec: BackupCodec(now: () => DateTime(2026, 11, 23)),
      );
  int restores = 0, clears = 0;
  bool throwOnRestore = false;
  Completer<void>? pending;
  @override
  Future<String> exportJson() async => testBackupJson();
  @override
  Future<BackupPreview> preview(String json) async =>
      BackupPreview(codec.decode(json), 1, 1);
  @override
  Future<BackupPreview> restore(BackupPreview preview) async {
    restores++;
    if (pending != null) await pending!.future;
    if (throwOnRestore) throw StateError('Penyimpanan tidak tersedia');
    return preview;
  }

  @override
  Future<DataCounts> counts() async => const DataCounts(1, 1, 1);
  @override
  Future<void> clearPersonal() async {
    clears++;
  }
}

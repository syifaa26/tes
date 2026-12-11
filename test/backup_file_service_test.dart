import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_fuel/core/services/backup_file_service.dart';
import 'package:q_fuel/features/settings/data/backup_codec.dart';
import 'package:q_fuel/features/settings/data/backup_document.dart';

class _Picker implements FilePicker {
  FilePickerResult? selection;
  String? destination = 'content://test/backup.json';
  Uint8List? saved;
  bool streamed = false;
  int cleanups = 0;
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #clearTemporaryFiles) {
      cleanups++;
      return Future<bool?>.value(true);
    }
    if (invocation.memberName == #saveFile) {
      saved = invocation.namedArguments[#bytes] as Uint8List?;
      return Future<String?>.value(destination);
    }
    if (invocation.memberName == #pickFiles) {
      streamed =
          invocation.namedArguments[#withReadStream] == true &&
          invocation.namedArguments[#withData] == false;
      return Future<FilePickerResult?>.value(selection);
    }
    throw UnimplementedError();
  }
}

void main() {
  test(
    'save mengirim UTF-8 ke pemilih mobile, pembatalan bukan sukses',
    () async {
      final picker = _Picker();
      final service = BackupFileService(
        picker: picker,
        saveHandledByPicker: true,
      );
      expect(await service.save('{"catatan":"Uji é"}'), isTrue);
      expect(utf8.decode(picker.saved!), '{"catatan":"Uji é"}');
      picker.destination = null;
      expect(await service.save('{}'), isFalse);
    },
  );
  test('desktop menyimpan berkas hanya ke tujuan yang dipilih', () async {
    final directory = await Directory.systemTemp.createTemp('qfuel_file_test_');
    try {
      final picker = _Picker()..destination = '${directory.path}/backup.json';
      final service = BackupFileService(
        picker: picker,
        saveHandledByPicker: false,
      );
      expect(await service.save('{"uji":1}'), isTrue);
      expect(await File(picker.destination!).readAsString(), '{"uji":1}');
    } finally {
      await directory.delete(recursive: true);
    }
  });
  test(
    'pick dibatalkan dan pembacaan stream mendukung UTF-8 lintas chunk',
    () async {
      final picker = _Picker();
      final service = BackupFileService(
        picker: picker,
        saveHandledByPicker: true,
      );
      expect(await service.pick(), isNull);
      final bytes = utf8.encode('{"uji":"é"}');
      picker.selection = FilePickerResult([
        PlatformFile(
          name: 'backup.json',
          size: 0,
          readStream: Stream.fromIterable(bytes.map((byte) => [byte])),
        ),
      ]);
      expect(await service.pick(), '{"uji":"é"}');
      expect(picker.streamed, isTrue);
      expect(picker.cleanups, 2);
    },
  );
  test(
    'batas ukuran diperiksa dari metadata dan byte nyata; UTF-8 rusak ditolak',
    () async {
      final picker = _Picker();
      final service = BackupFileService(
        picker: picker,
        saveHandledByPicker: true,
      );
      picker.selection = FilePickerResult([
        PlatformFile(name: 'besar.json', size: BackupCodec.maxBytes + 1),
      ]);
      await expectLater(service.pick(), throwsA(isA<BackupException>()));
      picker.selection = FilePickerResult([
        PlatformFile(
          name: 'besar.json',
          size: 0,
          readStream: Stream.value(Uint8List(BackupCodec.maxBytes + 1)),
        ),
      ]);
      await expectLater(service.pick(), throwsA(isA<BackupException>()));
      picker.selection = FilePickerResult([
        PlatformFile(
          name: 'rusak.json',
          size: 2,
          readStream: Stream.value([0xc3, 0x28]),
        ),
      ]);
      await expectLater(service.pick(), throwsA(isA<BackupException>()));
    },
  );
}

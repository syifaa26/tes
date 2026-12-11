import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:q_fuel/core/services/backup_file_service.dart';
import 'package:q_fuel/core/theme/app_theme.dart';
import 'package:q_fuel/features/settings/data/backup_repository.dart';
import 'package:q_fuel/features/settings/presentation/cubit/backup_cubit.dart';
import 'package:q_fuel/features/settings/presentation/screens/data_management_screen.dart';
import 'backup_flow_support.dart';

Future<void> _press(WidgetTester tester, String label) async {
  final finder = find.text(label);
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      250,
      scrollable: find.byType(Scrollable).last,
    );
  } else {
    await tester.ensureVisible(finder);
  }
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  test(
    'batal dan berkas invalid tidak melakukan penggantian atau sukses palsu',
    () async {
      final repository = TestBackupRepository();
      final files = TestBackupFiles()..saveResult = false;
      final cubit = BackupCubit(repository, files);
      await cubit.export();
      expect(cubit.state.message, 'Ekspor dibatalkan.');
      expect(cubit.state.error, isNull);
      files.selected = null;
      expect(await cubit.prepareImport(), isNull);
      expect(cubit.state.error, isNull);
      files.selected = '{}';
      expect(await cubit.prepareImport(), isNull);
      expect(cubit.state.error, isNotNull);
      expect(repository.restores, 0);
      expect(repository.clears, 0);
      await cubit.close();
    },
  );
  test(
    'impor harus punya pratinjau aktif, tidak menerima konfirmasi ganda dan gagal dapat diulang',
    () async {
      final repository = TestBackupRepository();
      final cubit = BackupCubit(repository, TestBackupFiles());
      final stale = await repository.preview(testBackupJson());
      await cubit.confirmImport(stale);
      expect(repository.restores, 0);
      final preview = (await cubit.prepareImport())!;
      repository.pending = Completer<void>();
      repository.throwOnRestore = true;
      final operation = cubit.confirmImport(preview);
      await cubit.confirmImport(preview);
      expect(repository.restores, 1);
      expect(cubit.state.busy, isTrue);
      repository.pending!.complete();
      await operation;
      expect(cubit.state.error, contains('Data pribadi lama dipertahankan'));
      expect(cubit.state.message, isNull);
      repository.throwOnRestore = false;
      final retry = (await cubit.prepareImport())!;
      await cubit.confirmImport(retry);
      expect(repository.restores, 2);
      expect(cubit.state.error, isNull);
      expect(cubit.state.message, contains('Impor berhasil'));
      await cubit.close();
    },
  );
  testWidgets(
    'ringkasan impor/peringatan tampil sebelum penggantian dan hapus wajib konfirmasi',
    (tester) async {
      final repository = TestBackupRepository();
      final files = TestBackupFiles();
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<BackupRepository>.value(value: repository),
            RepositoryProvider<BackupFileService>.value(value: files),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const DataManagementScreen(),
          ),
        ),
      );
      await _press(tester, 'Impor Cadangan');
      expect(find.text('Ganti data dengan cadangan?'), findsOneWidget);
      expect(find.text('1 kendaraan\n1 pengisian\n1 favorit'), findsOneWidget);
      expect(
        find.textContaining('favorit tidak dikenal akan dilewati'),
        findsOneWidget,
      );
      expect(repository.restores, 0);
      await _press(tester, 'Batal');
      expect(repository.restores, 0);
      await _press(tester, 'Impor Cadangan');
      await _press(tester, 'Ganti Data');
      expect(repository.restores, 1);
      expect(find.textContaining('Impor berhasil'), findsOneWidget);
      await _press(tester, 'Hapus Semua Data Pribadi');
      expect(find.text('Hapus semua data pribadi?'), findsOneWidget);
      await _press(tester, 'Batal');
      expect(repository.clears, 0);
      await _press(tester, 'Hapus Semua Data Pribadi');
      await _press(tester, 'Hapus Data Pribadi');
      expect(repository.clears, 1);
      expect(find.textContaining('Data pribadi telah dihapus'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        ConstrainedBox(
          constraints: const BoxConstraints.tightFor(width: 0, height: 0),
        ),
      );
    },
  );
}

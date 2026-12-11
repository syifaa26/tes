import 'package:path/path.dart' as p;
import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'database_schema.dart';

class AppDatabase {
  AppDatabase({DatabaseFactory? factory, String? path})
    : _factory = factory ?? databaseFactory,
      _path = path;

  final DatabaseFactory _factory;
  final String? _path;
  Future<Database>? _opening;
  final _changes = StreamController<void>.broadcast();
  Stream<void> get changes => _changes.stream;
  void notifyPersonalDataChanged() {
    if (!_changes.isClosed) _changes.add(null);
  }

  Future<void> dispose() async {
    await close();
    await _changes.close();
  }

  Future<Database> get database => _opening ??= _open();

  Future<Database> _open() async {
    try {
      final path =
          _path ?? p.join(await _factory.getDatabasesPath(), 'qfuel.db');
      return await _factory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: DatabaseSchema.version,
          onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
          onCreate: DatabaseSchema.create,
          onUpgrade: DatabaseSchema.upgrade,
          onDowngrade: (db, oldVersion, newVersion) async {
            throw StateError('Versi database lebih baru dari aplikasi');
          },
        ),
      );
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Future<void> close() async {
    final opening = _opening;
    if (opening == null) return;
    try {
      await (await opening).close();
    } finally {
      _opening = null;
    }
  }
}

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../../../core/database/database.dart';
import '../../../core/core.dart';
import '../domain/backup_service.dart';

const _requiredTables = [
  'users',
  'customers',
  'consultants',
  'orders',
  'payments',
];

class DriftBackupService implements BackupService {
  DriftBackupService(
    this._db, {
    required this._databaseFile,
    required this._tempDir,
    this._now = DateTime.now,
  });

  final AppDatabase _db;
  final Future<File> Function() _databaseFile;
  final Future<Directory> Function() _tempDir;
  final DateTime Function() _now;

  @override
  Future<File> createSnapshot() async {
    final dir = await _tempDir();
    final file = File(p.join(dir.path, backupFileName(_now())));
    await _vacuumInto(file);
    return file;
  }

  @override
  Future<void> discardSnapshot(File snapshot) async {
    if (await snapshot.exists()) await snapshot.delete();
  }

  @override
  Future<void> restoreFrom(String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw const DomainException('That file could not be found');
    }
    final live = await _databaseFile();

    // Stage next to the live file so the final swap is a same-volume rename.
    final staged = File('${live.path}.restore');
    if (await staged.exists()) await staged.delete();
    await source.copy(staged.path);
    try {
      _validate(staged);
    } catch (_) {
      await staged.delete();
      rethrow;
    }

    // Keep what is being replaced, in case the restore was a mistake.
    final safety = File(
      p.join(p.dirname(live.path), '$databaseName-before-restore.sqlite'),
    );
    await _vacuumInto(safety);

    await _db.close();
    try {
      for (final suffix in ['-wal', '-shm', '-journal']) {
        final sidecar = File('${live.path}$suffix');
        if (await sidecar.exists()) await sidecar.delete();
      }
      await staged.rename(live.path);
    } on FileSystemException {
      if (await staged.exists()) await staged.delete();
      throw const RestoreInterruptedException();
    }
  }

  /// `VACUUM INTO` takes a consistent snapshot even while the app is
  /// writing, and leaves no WAL or journal files behind.
  Future<void> _vacuumInto(File target) async {
    if (await target.exists()) await target.delete();
    await _db.customStatement('VACUUM INTO ?', [target.path]);
  }

  void _validate(File file) {
    const notBackup = DomainException('That file is not an Optical backup');
    sqlite.Database db;
    try {
      db = sqlite.sqlite3.open(file.path, mode: sqlite.OpenMode.readOnly);
    } on sqlite.SqliteException {
      throw notBackup;
    }
    try {
      final tables = db
          .select("SELECT name FROM sqlite_master WHERE type = 'table'")
          .map((r) => r['name'] as String)
          .toSet();
      if (!_requiredTables.every(tables.contains)) throw notBackup;

      final version = db.select('PRAGMA user_version').first.values.first;
      if (version is! int || version < 1) throw notBackup;
      if (version > _db.schemaVersion) {
        throw const DomainException(
          'This backup was made by a newer version of the app. '
          'Update the app first.',
        );
      }
      // Only the current schema is restorable; older backups are unsupported.
      if (version < _db.schemaVersion) {
        throw const DomainException(
          'This backup was made by an older version of the app '
          'and cannot be restored',
        );
      }

      final integrity = db.select('PRAGMA integrity_check').first.values.first;
      if (integrity != 'ok') {
        throw const DomainException('That backup file is damaged');
      }

      // Without an active Owner nobody could log in or manage users.
      final owners =
          db
                  .select(
                    "SELECT COUNT(*) AS n FROM users "
                    "WHERE role = 'owner' AND is_active = 1 AND deleted_at IS NULL",
                  )
                  .first['n']
              as int;
      if (owners == 0) {
        throw const DomainException(
          'That backup has no active Owner account, so nobody could log in',
        );
      }
    } on sqlite.SqliteException {
      throw notBackup;
    } finally {
      db.close();
    }
  }
}

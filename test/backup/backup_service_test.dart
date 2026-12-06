import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/core/database/database.dart';
import 'package:optical/features/auth/data/drift_user_repository.dart';
import 'package:optical/features/auth/data/password_hasher.dart';
import 'package:optical/features/backup/backup.dart';
import 'package:optical/features/backup/data/drift_backup_service.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

class _Env {
  _Env(this.dir) : file = File(p.join(dir.path, 'optical.sqlite')) {
    db = AppDatabase(NativeDatabase(file));
    service = DriftBackupService(
      db,
      databaseFile: () async => file,
      tempDir: () async => Directory(p.join(dir.path, 'tmp'))..createSync(),
      now: () => DateTime(2026, 12, 6, 14, 32),
    );
  }
  final Directory dir;
  final File file;
  late AppDatabase db;
  late DriftBackupService service;

  Future<void> addUser(String username, {UserRole role = UserRole.owner}) =>
      DriftUserRepository(db, const PasswordHasher(iterations: 1)).createUser(
        actingRole: UserRole.owner,
        username: username,
        displayName: username,
        password: 'secret12',
        role: role,
      );

  Future<List<String>> usernames(AppDatabase d) async =>
      (await d.select(d.users).get()).map((u) => u.username).toList()..sort();
}

void main() {
  late Directory dir;
  late _Env env;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('optical_backup_test');
    env = _Env(dir);
  });

  tearDown(() async {
    try {
      await env.db.close();
    } catch (_) {}
    dir.deleteSync(recursive: true);
  });

  test('file name carries the date and time', () {
    expect(
      backupFileName(DateTime(2026, 1, 5, 9, 7)),
      'optical-backup-2026-01-05-0907.sqlite',
    );
  });

  test('snapshot is a standalone copy of the data', () async {
    await env.addUser('alice');
    final snap = await env.service.createSnapshot();
    expect(p.basename(snap.path), 'optical-backup-2026-12-06-1432.sqlite');

    await env.addUser('bob', role: UserRole.staff); // after the snapshot
    final copy = AppDatabase(NativeDatabase(snap));
    expect(await env.usernames(copy), ['alice']);
    await copy.close();

    await env.service.discardSnapshot(snap);
    expect(snap.existsSync(), isFalse);
  });

  test('restore replaces the data and keeps a safety copy', () async {
    await env.addUser('alice');
    final snap = await env.service.createSnapshot();
    await env.addUser('bob', role: UserRole.staff);

    await env.service.restoreFrom(snap.path);

    // The provider disposes the old database again after a restore.
    await env.db.close();

    // Reopening the live file shows the backed-up state.
    final reopened = AppDatabase(NativeDatabase(env.file));
    expect(await env.usernames(reopened), ['alice']);
    await reopened.close();
    expect(File('${env.file.path}.restore').existsSync(), isFalse);

    // The data that was replaced is still recoverable.
    final safety = AppDatabase(
      NativeDatabase(File(p.join(dir.path, 'optical-before-restore.sqlite'))),
    );
    expect(await env.usernames(safety), ['alice', 'bob']);
    await safety.close();
  });

  test('a backup from before prescriptions existed restores and gains the '
      'table', () async {
    await env.addUser('alice');
    final snap = await env.service.createSnapshot();
    final raw = sqlite.sqlite3.open(snap.path);
    raw.execute('DROP TABLE prescriptions');
    raw.close();

    await env.service.restoreFrom(snap.path);
    await env.db.close();

    final reopened = AppDatabase(NativeDatabase(env.file));
    expect(await env.usernames(reopened), ['alice']);
    expect(await reopened.select(reopened.prescriptions).get(), isEmpty);
    await reopened.close();
  });

  /// Expects the restore to fail and leave the live data untouched.
  Future<void> expectRejected(String path, String message) async {
    final before = await env.usernames(env.db);
    await expectLater(
      env.service.restoreFrom(path),
      throwsA(
        isA<DomainException>().having(
          (e) => e.message,
          'message',
          contains(message),
        ),
      ),
    );
    // Live database untouched and still open.
    expect(await env.usernames(env.db), before);
    expect(File('${env.file.path}.restore').existsSync(), isFalse);
  }

  test('rejects a missing file', () async {
    await env.addUser('alice');
    await expectRejected(p.join(dir.path, 'nope.sqlite'), 'could not be found');
  });

  test('rejects a file that is not sqlite', () async {
    await env.addUser('alice');
    final f = File(p.join(dir.path, 'junk.sqlite'))
      ..writeAsStringSync('this is not a database' * 50);
    await expectRejected(f.path, 'not an Optical backup');
  });

  test('rejects a sqlite file from some other app', () async {
    await env.addUser('alice');
    final f = File(p.join(dir.path, 'other.sqlite'));
    sqlite.sqlite3.open(f.path)
      ..execute('CREATE TABLE notes (id INTEGER)')
      ..close();
    await expectRejected(f.path, 'not an Optical backup');
  });

  test('rejects a backup from a newer schema', () async {
    await env.addUser('alice');
    final snap = await env.service.createSnapshot();
    sqlite.sqlite3.open(snap.path)
      ..execute('PRAGMA user_version = 99')
      ..close();
    await expectRejected(snap.path, 'newer version');
  });

  test('rejects a backup with no active owner', () async {
    await env.addUser('alice');
    await env.addUser('bob', role: UserRole.staff);
    final snap = await env.service.createSnapshot();
    sqlite.sqlite3.open(snap.path)
      ..execute("UPDATE users SET is_active = 0 WHERE role = 'owner'")
      ..close();
    await expectRejected(snap.path, 'no active Owner');
  });
}

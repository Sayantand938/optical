import 'dart:io';

import '../../../core/core.dart';

/// Backup is a copy of the whole SQLite file. Restore replaces the live
/// database with such a copy.
abstract interface class BackupService {
  /// Writes a consistent snapshot of the live database to a new temporary
  /// file and returns it. The caller moves or shares it, then calls
  /// [discardSnapshot].
  Future<File> createSnapshot();

  Future<void> discardSnapshot(File snapshot);

  /// Checks [sourcePath] is a usable backup, keeps a safety copy of the
  /// current data, then swaps the file in. Throws a `DomainException` for a
  /// bad file, leaving the live database untouched.
  ///
  /// On success the database this service was built with is closed: the
  /// caller must drop its providers and sign the user out. A
  /// [RestoreInterruptedException] also leaves it closed, but with the old
  /// data in place: the caller only needs to reopen it.
  Future<void> restoreFrom(String sourcePath);
}

/// Thrown when a restore fails after the live database was already closed.
/// The live file is unchanged, but the caller must reopen the database
/// (invalidate `databaseProvider`).
class RestoreInterruptedException extends DomainException {
  const RestoreInterruptedException()
    : super(
        'The restore could not be completed. Your data is unchanged; '
        'try again.',
      );
}

/// `optical-backup-2026-12-06-1432.sqlite`
String backupFileName(DateTime at) {
  String two(int n) => n.toString().padLeft(2, '0');
  return 'optical-backup-${at.year}-${two(at.month)}-${two(at.day)}'
      '-${two(at.hour)}${two(at.minute)}.sqlite';
}

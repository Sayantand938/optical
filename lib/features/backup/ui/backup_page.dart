import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../domain/backup_service.dart';

/// Owner-only: export the database file and restore from one.
class BackupPage extends ConsumerStatefulWidget {
  const BackupPage({super.key});

  @override
  ConsumerState<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends ConsumerState<BackupPage> with BusyRunner {
  bool get _canShare => Platform.isAndroid || Platform.isIOS;

  void _info(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  /// Runs [action] with the buttons disabled, reporting errors as a snackbar.
  Future<void> _run(Future<void> Function() action) => runBusy(action);

  Future<void> _saveToFile() => _run(() async {
    final service = ref.read(backupServiceProvider);
    final snapshot = await service.createSnapshot();
    try {
      final saved = await FilePicker.saveFile(
        dialogTitle: 'Save backup',
        fileName: snapshot.uri.pathSegments.last,
        bytes: await snapshot.readAsBytes(),
      );
      if (saved != null && mounted) _info('Backup saved');
    } finally {
      await service.discardSnapshot(snapshot);
    }
  });

  Future<void> _share() => _run(() async {
    final service = ref.read(backupServiceProvider);
    final snapshot = await service.createSnapshot();
    try {
      await SharePlus.instance.share(
        ShareParams(files: [XFile(snapshot.path)], title: 'Optical backup'),
      );
    } finally {
      await service.discardSnapshot(snapshot);
    }
  });

  Future<void> _restore() async {
    final ok = await confirm(
      context,
      title: 'Restore from backup?',
      message:
          'This replaces ALL current data (orders, customers, payments and '
          'accounts) with the contents of the backup file. Anything entered '
          'since that backup is lost, and you will be logged out. A copy of '
          'the current data is kept on this device first.',
      confirmLabel: 'Choose file',
    );
    if (!ok || !mounted) return;

    await _run(() async {
      final picked = await FilePicker.pickFile(dialogTitle: 'Choose backup');
      if (picked == null) return;
      final path = picked.path;
      if (path == null) {
        throw const DomainException('That file could not be opened');
      }
      try {
        await ref.read(backupServiceProvider).restoreFrom(path);
      } on RestoreInterruptedException {
        // The database was closed but is unchanged: just reopen it.
        ref.invalidate(databaseProvider);
        rethrow;
      }

      // The service closed the database. Tell the user before the session
      // ends, then rebuild everything from the restored file.
      if (mounted) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Text('Restore complete'),
            content: const Text(
              'Log in again with an account from the backup.',
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
      await ref.read(sessionStoreProvider).clear();
      ref.invalidate(databaseProvider);
      ref.invalidate(authControllerProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup'),
        actions: const [AccountMenuButton()],
      ),
      body: ContentWidth(
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, listBottomInset(context)),
          children: [
            if (busy) const LinearProgressIndicator(),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Text('Export', style: theme.textTheme.titleMedium),
                    const Text(
                      'Saves a copy of all shop data. Back up regularly and '
                      'keep copies off this device. The file holds customer '
                      'details and login hashes, so store it somewhere safe.',
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: busy ? null : _saveToFile,
                          icon: const Icon(Icons.save_alt),
                          label: const Text('Save to file'),
                        ),
                        if (_canShare)
                          OutlinedButton.icon(
                            onPressed: busy ? null : _share,
                            icon: const Icon(Icons.share_outlined),
                            label: const Text('Share'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Text('Restore', style: theme.textTheme.titleMedium),
                    const Text(
                      'Replaces everything with a previously exported backup. '
                      'This is also the way back in if a password is lost.',
                    ),
                    OutlinedButton.icon(
                      onPressed: busy ? null : _restore,
                      icon: const Icon(Icons.restore),
                      label: const Text('Restore from file'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

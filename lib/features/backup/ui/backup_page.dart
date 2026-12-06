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
    final wide = isWideLayout(context);

    final export = _ActionTile(
      icon: Icons.save_alt,
      title: 'Export',
      text:
          'Saves a copy of all shop data. Back up regularly and '
          'keep copies off this device. The file holds customer '
          'details and login hashes, so store it somewhere safe.',
      actions: [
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
    );
    final restore = _ActionTile(
      icon: Icons.restore,
      title: 'Restore',
      tint: theme.colorScheme.error,
      text:
          'Replaces everything with a previously exported backup. '
          'This is also the way back in if a password is lost.',
      actions: [
        OutlinedButton.icon(
          onPressed: busy ? null : _restore,
          icon: const Icon(Icons.restore),
          label: const Text('Restore from file'),
          style: OutlinedButton.styleFrom(
            foregroundColor: theme.colorScheme.error,
          ),
        ),
      ],
    );
    final progress = busy
        ? const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: LinearProgressIndicator(),
          )
        : const SizedBox.shrink();

    if (!wide) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Backup'),
          actions: const [AccountMenuButton()],
        ),
        body: ContentWidth(
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, 4, 16, listBottomInset(context)),
            children: [
              progress,
              const FadeSlideIn(child: _BackupHero(fill: false)),
              const SizedBox(height: 12),
              FadeSlideIn(index: 1, child: export),
              const SizedBox(height: 12),
              FadeSlideIn(index: 2, child: restore),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      body: ContentWidth(
        maxWidth: Sizes.desktopMax,
        child: ListView(
          padding: kDesktopPadding,
          children: [
            const PageHeader(
              title: 'Backup',
              subtitle: 'Save a copy of all shop data, or restore one',
            ),
            const SizedBox(height: 20),
            progress,
            // The bento: what a backup holds on the left, the two actions
            // stacked on the right, both the same height.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  const Expanded(
                    flex: 5,
                    child: FadeSlideIn(child: _BackupHero(fill: true)),
                  ),
                  Expanded(
                    flex: 7,
                    child: Column(
                      spacing: 16,
                      children: [
                        Expanded(child: FadeSlideIn(index: 1, child: export)),
                        Expanded(child: FadeSlideIn(index: 2, child: restore)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What a backup holds, on the hero gradient.
class _BackupHero extends StatelessWidget {
  const _BackupHero({required this.fill});

  /// The tile is stretched to a given height (wide layouts only).
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final oc = context.oc;
    Widget item(IconData icon, String text) => Row(
      spacing: 10,
      children: [
        Icon(icon, size: 20, color: oc.glint),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyLarge?.copyWith(color: oc.onHero),
          ),
        ),
      ],
    );
    return HeroPanel(
      padding: const EdgeInsets.all(24),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
          spacing: 18,
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: oc.onHero.withValues(alpha: 0.16),
                shape: squircle(Radii.medium),
              ),
              child: Icon(Icons.cloud_upload_outlined, color: oc.onHero),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Text(
                  'Everything in one file',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: oc.onHero,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'A backup is a copy of the whole shop database.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: oc.onHero.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
            if (fill) const Spacer(),
            Divider(height: 1, color: oc.onHero.withValues(alpha: 0.2)),
            item(Icons.receipt_long_outlined, 'Orders and payments'),
            item(Icons.groups_outlined, 'Customers and consultants'),
            item(Icons.admin_panel_settings_outlined, 'Accounts and logins'),
          ],
        ),
      ),
    );
  }
}

/// One action card: icon, heading, a few lines and its buttons.
class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.text,
    required this.actions,
    this.tint,
  });
  final IconData icon;
  final String title;
  final String text;
  final List<Widget> actions;

  /// Colour of the icon, for a risky action. Null for the theme colour.
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = tint ?? scheme.primary;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: 14,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Row(
                spacing: 12,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: ShapeDecoration(
                      color: color.withValues(alpha: 0.12),
                      shape: squircle(Radii.small),
                    ),
                    child: Icon(icon, size: 20, color: color),
                  ),
                  Text(title, style: theme.textTheme.titleMedium),
                ],
              ),
              Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          Wrap(spacing: 8, runSpacing: 8, children: actions),
        ],
      ),
    );
  }
}

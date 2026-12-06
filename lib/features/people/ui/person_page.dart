import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../domain/person.dart';

String _capitalize(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// The page around a person form: add (`id == null`) or edit, with loading,
/// error and not-found states and an Archive button for Owners.
///
/// [noun] is lower case ("customer"). [formFor] builds the form for the
/// loaded person, or for a new one when it receives null.
class PersonPage<T extends Person> extends ConsumerWidget {
  const PersonPage({
    super.key,
    required this.noun,
    required this.id,
    required this.listRoute,
    required this.lookup,
    required this.archive,
    required this.formFor,
  });

  final String noun;
  final String? id;

  /// Where to go after archiving: the person's profile is gone from the list.
  final String listRoute;
  final AsyncValue<T?> Function(WidgetRef ref, String id) lookup;
  final Future<void> Function(WidgetRef ref, String id, UserRole role) archive;
  final Widget Function(T? initial) formFor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = _capitalize(noun);
    final id = this.id;
    if (id == null) {
      return _frame(context, ref, title: 'New $noun', body: formFor(null));
    }
    return lookup(ref, id).when(
      loading: () => _frame(
        context,
        ref,
        title: title,
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => _frame(
        context,
        ref,
        title: title,
        body: Center(child: Text('$e')),
      ),
      data: (p) => p == null
          ? _frame(
              context,
              ref,
              title: title,
              body: EmptyState(
                icon: Icons.search_off,
                message: '$title not found',
              ),
            )
          : _frame(
              context,
              ref,
              title: 'Edit $noun',
              person: p,
              body: formFor(p),
            ),
    );
  }

  Widget _frame(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required Widget body,
    T? person,
  }) {
    final canArchive = ref.watch(permissionsProvider).canArchiveRecords;
    final archiveButton = person != null && canArchive
        ? () => _archive(context, ref, person)
        : null;
    if (isWideLayout(context)) {
      // Same header as the profile page: back, title, then the action.
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      return Scaffold(
        body: ContentWidth(
          maxWidth: Sizes.desktopMax,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 28, 32, 12),
                child: Row(
                  spacing: 14,
                  children: [
                    IconButton.outlined(
                      tooltip: 'Back',
                      onPressed: () => context.canPop()
                          ? context.pop()
                          : context.go(listRoute),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    Expanded(
                      child: Text(title, style: theme.textTheme.titleLarge),
                    ),
                    if (archiveButton != null)
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: scheme.error,
                        ),
                        onPressed: archiveButton,
                        icon: const Icon(Icons.archive_outlined),
                        label: const Text('Archive'),
                      ),
                  ],
                ),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (archiveButton != null)
            IconButton(
              tooltip: 'Archive',
              icon: const Icon(Icons.archive_outlined),
              onPressed: archiveButton,
            ),
        ],
      ),
      body: ContentWidth(child: body),
    );
  }

  Future<void> _archive(BuildContext context, WidgetRef ref, T person) async {
    final ok = await confirm(
      context,
      title: 'Archive $noun?',
      message:
          '${person.displayName} will be hidden from search. '
          'Their old orders keep the name.',
      confirmLabel: 'Archive',
    );
    if (!ok || !context.mounted) return;
    final archived = await guarded(
      context,
      () => archive(ref, person.id, ref.read(currentRoleProvider)),
    );
    if (archived && context.mounted) context.go(listRoute);
  }
}

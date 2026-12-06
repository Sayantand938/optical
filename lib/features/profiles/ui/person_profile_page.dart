import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../../orders/orders.dart';
import '../../people/people.dart';
import '../domain/person_stats.dart';
import 'order_timeline.dart';
import 'profile_hero.dart';
import 'profile_stats.dart';

String _capitalize(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// The read-only page that opens when a customer or consultant is tapped:
/// their details, a row of stats, then every order they have on a timeline.
/// Edit and Delete sit under the kebab menu.
///
/// [noun] is lower case ("customer"). The stats come from [statsFor], so
/// each kind picks the numbers that matter to it.
class PersonProfilePage<T extends Person> extends ConsumerWidget {
  const PersonProfilePage({
    super.key,
    required this.noun,
    required this.id,
    required this.basePath,
    required this.lookup,
    required this.archive,
    required this.detailHeader,
    required this.detailOf,
    required this.filterFor,
    required this.statsFor,
    required this.counterpart,
  });

  final String noun;
  final String id;

  /// Route of the list, e.g. `/customers`; `/<id>/edit` hangs off it.
  final String basePath;
  final AsyncValue<T?> Function(WidgetRef ref, String id) lookup;
  final Future<void> Function(WidgetRef ref, String id, UserRole role) archive;

  /// Name and value of the field that differs per kind (age group, role).
  final String detailHeader;
  final String Function(T person) detailOf;

  /// The orders query for this person.
  final OrderFilter Function(String id) filterFor;
  final List<ProfileStat> Function(PersonStats stats, bool revenue) statsFor;

  /// Who is on the other side of an order: shown on each timeline entry.
  final String? Function(OrderListItem item) counterpart;

  void _back(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(basePath);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = _capitalize(noun);
    final back = IconButton(
      icon: const BackButtonIcon(),
      tooltip: 'Back',
      onPressed: () => _back(context),
    );
    Widget frame(Widget body) => Scaffold(
      appBar: AppBar(leading: back, title: Text(title)),
      body: body,
    );
    return lookup(ref, id).when(
      loading: () => frame(const Center(child: CircularProgressIndicator())),
      error: (e, _) => frame(Center(child: Text('$e'))),
      data: (p) => p == null
          ? frame(
              EmptyState(icon: Icons.search_off, message: '$title not found'),
            )
          : _Profile<T>(page: this, person: p),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, T person) async {
    final ok = await confirm(
      context,
      title: 'Delete $noun?',
      message:
          '${person.displayName} will be removed from the list. '
          'Their old orders keep the name.',
      confirmLabel: 'Delete',
    );
    if (!ok || !context.mounted) return;
    final done = await guarded(
      context,
      () => archive(ref, person.id, ref.read(currentRoleProvider)),
    );
    if (done && context.mounted) context.go(basePath);
  }
}

enum _Action { edit, delete }

class _Profile<T extends Person> extends ConsumerWidget {
  const _Profile({required this.page, required this.person});
  final PersonProfilePage<T> page;
  final T person;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final perms = ref.watch(permissionsProvider);
    final wide = isWideLayout(context);

    final menu = PopupMenuButton<_Action>(
      tooltip: 'More',
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (a) {
        switch (a) {
          case _Action.edit:
            unawaited(context.push('${page.basePath}/${person.id}/edit'));
          case _Action.delete:
            unawaited(page._delete(context, ref, person));
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: _Action.edit,
          child: Row(
            spacing: 12,
            children: [Icon(Icons.edit_outlined), Text('Edit')],
          ),
        ),
        if (perms.canArchiveRecords)
          PopupMenuItem(
            value: _Action.delete,
            child: Row(
              spacing: 12,
              children: [
                Icon(Icons.delete_outline_rounded, color: scheme.error),
                Text('Delete', style: TextStyle(color: scheme.error)),
              ],
            ),
          ),
      ],
    );

    final back = IconButton(
      icon: const BackButtonIcon(),
      tooltip: 'Back',
      onPressed: () => page._back(context),
    );

    final hero = ProfileHero(
      person: person,
      noun: _capitalize(page.noun),
      detail: page.detailOf(person),
      fill: wide,
    );
    final history = _History<T>(page: page);

    if (!wide) {
      return Scaffold(
        appBar: AppBar(
          leading: back,
          title: Text(_capitalize(page.noun)),
          actions: [menu],
        ),
        body: ContentWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
            children: [
              FadeSlideIn(child: hero),
              const SizedBox(height: 12),
              FadeSlideIn(
                index: 1,
                child: _WithOrders<T>(
                  page: page,
                  builder: (_, items, stats, revenue) => StatBento(
                    stats: page.statsFor(stats, revenue),
                    wide: false,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              history,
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
            Row(
              spacing: 14,
              children: [
                IconButton.outlined(
                  tooltip: 'Back',
                  onPressed: () => page._back(context),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                Expanded(
                  child: Text(
                    _capitalize(page.noun),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                menu,
              ],
            ),
            const SizedBox(height: 16),
            // The bento: identity on the left, stat tiles on the right,
            // both the same height.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  Expanded(flex: 5, child: FadeSlideIn(child: hero)),
                  Expanded(
                    flex: 7,
                    child: FadeSlideIn(
                      index: 1,
                      child: _WithOrders<T>(
                        page: page,
                        builder: (_, items, stats, revenue) => StatBento(
                          stats: page.statsFor(stats, revenue),
                          wide: true,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            history,
          ],
        ),
      ),
    );
  }
}

/// Watches the person's orders and hands the loaded list, its stats and
/// whether revenue may be shown to [builder].
class _WithOrders<T extends Person> extends ConsumerWidget {
  const _WithOrders({required this.page, required this.builder});
  final PersonProfilePage<T> page;
  final Widget Function(
    BuildContext context,
    List<OrderListItem> items,
    PersonStats stats,
    bool revenue,
  )
  builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(orderListProvider(page.filterFor(page.id)));
    final revenue = ref.watch(permissionsProvider).canViewRevenue;
    return orders.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Center(child: Text('$e')),
      data: (items) => builder(
        context,
        items,
        PersonStats.of(items, ref.watch(todayProvider)),
        revenue,
      ),
    );
  }
}

/// The order timeline under its heading.
class _History<T extends Person> extends StatelessWidget {
  const _History({required this.page});
  final PersonProfilePage<T> page;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _WithOrders<T>(
      page: page,
      builder: (context, items, _, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          FadeSlideIn(
            index: 2,
            child: Row(
              spacing: 8,
              children: [
                Text('Order history', style: theme.textTheme.titleMedium),
                Text(
                  '${items.length}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontFeatures: tabularFigures,
                  ),
                ),
              ],
            ),
          ),
          if (items.isEmpty)
            const EmptyState(
              icon: Icons.receipt_long_outlined,
              message: 'No orders yet',
            )
          else
            OrderTimeline(items: items, counterpart: page.counterpart),
        ],
      ),
    );
  }
}

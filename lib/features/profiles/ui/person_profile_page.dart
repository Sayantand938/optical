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

/// One tile in the stats grid of a profile.
class ProfileStat {
  const ProfileStat.count(
    this.label,
    this.icon,
    int this.number,
    this.hint, {
    this.format,
    this.warn = false,
    this.progress,
  }) : text = null;

  const ProfileStat.text(this.label, this.icon, String this.text, this.hint)
    : number = null,
      format = null,
      warn = false,
      progress = null;

  final String label;
  final IconData icon;
  final String hint;
  final int? number;
  final String Function(int)? format;
  final String? text;

  /// Draw the value in the warning colour.
  final bool warn;

  /// 0..1: shows a progress bar under the hint.
  final double? progress;
}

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
            context.push('${page.basePath}/${person.id}/edit');
          case _Action.delete:
            page._delete(context, ref, person);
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

    final hero = _ProfileHero(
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
                  builder: (_, items, stats, revenue) => _StatBento(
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
                        builder: (_, items, stats, revenue) => _StatBento(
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
        PersonStats.of(items, DateTime.now()),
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

/// Stat tiles in rows of two. On wide screens the rows fill the height they
/// are given and pair a wide tile with a narrow one, the wide slot alternating
/// by row (the bento look);
/// on phones they are equal and as tall as their content.
/// How much a tile has to show: its value and hint, and a progress bar
/// (counted as a few characters).
int _weight(ProfileStat s) =>
    (s.number != null ? (s.format ?? (v) => '$v')(s.number!) : s.text!).length +
    s.hint.length +
    (s.progress == null ? 0 : 8);

/// Puts the tile with more to show in the wide slot of its row. The wide
/// slot always alternates (left, then right), so the edges between columns
/// never line up from one row to the next; that stagger is the bento look.
/// Tiles that weigh about the same keep their order.
List<ProfileStat> _arranged(List<ProfileStat> pair, {required bool wideLeft}) {
  final diff = _weight(pair[0]) - _weight(pair[1]);
  if (diff.abs() <= 2) return pair;
  final firstIsHeavier = diff > 0;
  return firstIsHeavier == wideLeft ? pair : pair.reversed.toList();
}

class _StatBento extends StatelessWidget {
  const _StatBento({required this.stats, required this.wide});
  final List<ProfileStat> stats;
  final bool wide;

  Widget _tile(BuildContext context, ProfileStat s) {
    final scheme = Theme.of(context).colorScheme;
    return StatCard(
      label: s.label,
      hint: s.hint,
      icon: s.icon,
      tint: s.warn ? scheme.error : null,
      footer: s.progress == null ? null : PaidBar(fraction: s.progress!),
      // Shrinks a long amount instead of overflowing a narrow phone card.
      value: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: s.number != null
            ? CountUp(value: s.number!, format: s.format ?? (v) => '$v')
            : Text(s.text!, maxLines: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < stats.length; i += 2) {
      final wideLeft = (i ~/ 2).isEven;
      var pair = stats.sublist(i, (i + 2).clamp(0, stats.length));
      if (wide && pair.length == 2) pair = _arranged(pair, wideLeft: wideLeft);
      final flexes = wide && pair.length == 2
          ? (wideLeft ? [3, 2] : [2, 3])
          : [1, 1];
      final row = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          for (var j = 0; j < pair.length; j++)
            Expanded(flex: flexes[j], child: _tile(context, pair[j])),
        ],
      );
      rows.add(wide ? Expanded(child: row) : IntrinsicHeight(child: row));
    }
    return Column(spacing: 12, children: rows);
  }
}

/// The identity tile: avatar, name, what they are and how to reach them.
class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.person,
    required this.noun,
    required this.detail,
    this.fill = false,
  });
  final Person person;
  final String noun;
  final String detail;

  /// The tile is stretched to a given height: the contact details drop to
  /// the bottom, so the space opens up between them and the name instead of
  /// as a blank patch under them. Needs bounded height, so wide layouts only.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final oc = context.oc;
    final fields = <(IconData, String, String)>[
      // Phone and gender are always shown, side by side on the first row.
      (Icons.phone_outlined, 'Phone', person.phone1),
      (
        Icons.person_outline_rounded,
        'Gender',
        person.gender?.label ?? 'Not set',
      ),
      if (person.phone2 != null && person.phone2!.isNotEmpty)
        (Icons.phone_forwarded_outlined, 'Alternate phone', person.phone2!),
      if (person.address != null && person.address!.isNotEmpty)
        (Icons.location_on_outlined, 'Address', person.address!),
    ];
    final rows = <List<(IconData, String, String)>>[];
    final shortFields = [
      for (final f in fields)
        if (f.$2 != 'Address') f,
    ];
    for (var i = 0; i < shortFields.length; i += 2) {
      rows.add(shortFields.sublist(i, (i + 2).clamp(0, shortFields.length)));
    }
    rows.addAll([
      for (final f in fields)
        if (f.$2 == 'Address') [f],
    ]);
    Widget pill(String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: ShapeDecoration(
        color: oc.onHero.withValues(alpha: 0.16),
        shape: const StadiumBorder(),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(color: oc.onHero),
      ),
    );
    return HeroPanel(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 18,
        mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
        children: [
          // Wide: avatar above the name, which uses the tile's height.
          // Phone: avatar beside it.
          Flex(
            direction: fill ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              InitialAvatar(person.fullName, radius: fill ? 40 : 30),
              _MaybeExpanded(
                expand: !fill,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Text(
                      person.displayName,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: oc.onHero,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [pill(noun), pill(detail)],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (fill) const Spacer(),
          Divider(height: 1, color: oc.onHero.withValues(alpha: 0.2)),
          // Short fields sit two to a row; an address takes the full row.
          for (final row in rows)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                for (final (icon, label, value) in row)
                  Expanded(
                    child: _HeroField(icon: icon, label: label, value: value),
                  ),
                if (row.length == 1 && row.single.$2 != 'Address')
                  const Spacer(),
              ],
            ),
        ],
      ),
    );
  }
}

class _HeroField extends StatelessWidget {
  const _HeroField({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final oc = context.oc;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Icon(icon, size: 20, color: oc.glint),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: oc.onHero.withValues(alpha: 0.7),
                ),
              ),
              SelectableText(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: oc.onHero,
                  fontFeatures: tabularFigures,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// [Expanded] when [expand], otherwise the child as it is.
class _MaybeExpanded extends StatelessWidget {
  const _MaybeExpanded({required this.expand, required this.child});
  final bool expand;
  final Widget child;

  @override
  Widget build(BuildContext context) => expand ? Expanded(child: child) : child;
}

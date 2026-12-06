import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../domain/person.dart';
import '../domain/person_filter.dart';
import 'person_filter_button.dart';

const _cols = [
  Col.flex(3, min: 220),
  Col.fixed(150),
  Col.fixed(170),
  Col.fixed(80),
  Col.fixed(16),
];

/// The customers or consultants page on a wide window: a table with order
/// counts. Pairs with [PeopleListPage], which supplies the same labels.
class WidePeopleView<T extends Person> extends ConsumerWidget {
  const WidePeopleView({
    super.key,
    required this.title,
    required this.noun,
    required this.searchHint,
    required this.addLabel,
    required this.basePath,
    required this.detailHeader,
    required this.detailOf,
    required this.detailOptions,
    required this.watch,
    required this.watchOrderCounts,
    required this.query,
    required this.onQuery,
    required this.filter,
    required this.onFilter,
  });

  final String title;

  /// Lower case singular, e.g. `customer`.
  final String noun;
  final String searchHint;
  final String addLabel;

  /// Route of the list, e.g. `/customers`; `/new` and `/<id>` hang off it.
  final String basePath;

  /// Header and value of the one column that differs per kind of person.
  final String detailHeader;
  final String Function(T person) detailOf;

  /// Every value of the kind-specific column, for the filter menu.
  final List<String> detailOptions;
  final AsyncValue<List<T>> Function(WidgetRef ref, String query) watch;
  final AsyncValue<Map<String, int>> Function(WidgetRef ref) watchOrderCounts;
  final String query;
  final ValueChanged<String> onQuery;
  final PersonFilter filter;
  final ValueChanged<PersonFilter> onFilter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = watch(ref, query).whenData((l) => filter.apply(l, detailOf));
    final counts = watchOrderCounts(ref).value ?? const {};
    final muted = TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final nameHeader = '${noun[0].toUpperCase()}${noun.substring(1)}';
    // The cards count everyone, whatever is typed in the search box.
    final all = watch(ref, '').value ?? const [];
    final withOrders = all.where((p) => (counts[p.id] ?? 0) > 0).length;
    final orderTotal = all.fold(0, (sum, p) => sum + (counts[p.id] ?? 0));

    return Scaffold(
      body: ContentWidth(
        maxWidth: Sizes.desktopMax,
        child: ListView(
          padding: kDesktopPadding,
          children: [
            PageHeader(
              title: title,
              subtitle: people.maybeWhen(
                data: (l) => l.length == 1 ? '1 $noun' : '${l.length} ${noun}s',
                orElse: () => null,
              ),
            ),
            const SizedBox(height: 20),
            FadeSlideIn(
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: StatCard(
                      label: '${nameHeader}s',
                      icon: Icons.groups_outlined,
                      value: CountUp(value: all.length, format: (v) => '$v'),
                      hint: 'On the books',
                    ),
                  ),
                  Expanded(
                    child: StatCard(
                      label: 'With orders',
                      icon: Icons.receipt_long_outlined,
                      value: CountUp(value: withOrders, format: (v) => '$v'),
                      hint: 'At least one order',
                    ),
                  ),
                  Expanded(
                    child: StatCard(
                      label: 'Orders',
                      icon: Icons.shopping_bag_outlined,
                      value: CountUp(value: orderTotal, format: (v) => '$v'),
                      hint: 'Across all ${noun}s',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: InlineSearch(
                    hint: searchHint,
                    onChanged: onQuery,
                    suffix: PersonFilterButton(
                      filter: filter,
                      onChanged: onFilter,
                      detailHeader: detailHeader,
                      detailOptions: detailOptions,
                    ),
                  ),
                ),
                AddIconButton(
                  tooltip: addLabel,
                  icon: Icons.person_add_alt_1_outlined,
                  onPressed: () => context.push('$basePath/new'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            people.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Center(child: Text('$e')),
              data: (list) => DataTableCard(
                cols: _cols,
                headers: [nameHeader, 'Phone', detailHeader, 'Orders', ''],
                empty: query.isEmpty && !filter.active
                    ? 'No ${noun}s yet. Add the first one with “$addLabel”.'
                    : 'No ${noun}s match',
                rows: [
                  for (final p in list)
                    _PersonRow(
                      person: p,
                      detail: detailOf(p),
                      orders: counts[p.id] ?? 0,
                      muted: muted,
                      onTap: () => context.push('$basePath/${p.id}'),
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

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.person,
    required this.detail,
    required this.orders,
    required this.muted,
    required this.onTap,
  });

  final Person person;
  final String detail;
  final int orders;
  final TextStyle muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TableRowLink(
      onTap: onTap,
      semanticLabel: '${person.displayName}, $orders orders',
      child: GridRow(
        cols: _cols,
        cells: [
          Row(
            spacing: 12,
            children: [
              InitialAvatar(person.fullName),
              Expanded(
                child: Text(
                  person.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(fontSize: 15),
                ),
              ),
            ],
          ),
          Text(
            person.phone1,
            style: const TextStyle(fontFeatures: tabularFigures),
          ),
          Text(detail, style: muted),
          Text(
            '$orders',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontFeatures: tabularFigures,
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 18, color: muted.color),
        ],
      ),
    );
  }
}

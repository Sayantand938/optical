import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../domain/person.dart';
import '../domain/person_filter.dart';
import 'person_filter_button.dart';

/// A searchable list of people with an Add button: the whole customers or
/// consultants page. [wide] may supply a desktop layout for wide windows.
class PeopleListPage<T extends Person> extends ConsumerStatefulWidget {
  const PeopleListPage({
    super.key,
    required this.title,
    required this.noun,
    required this.searchHint,
    required this.addLabel,
    required this.emptyIcon,
    required this.basePath,
    required this.watch,
    required this.subtitleOf,
    required this.detailHeader,
    required this.detailOptions,
    required this.detailOf,
    required this.watchOrderCounts,
    this.wide,
  });

  final String title;

  /// Lower case singular, for the empty message ("No customers yet").
  final String noun;
  final String searchHint;
  final String addLabel;
  final IconData emptyIcon;

  /// Route of the list, e.g. `/customers`; `/new` and `/<id>` hang off it.
  final String basePath;
  final AsyncValue<List<T>> Function(WidgetRef ref, String query) watch;
  final String Function(T person) subtitleOf;

  /// The kind-specific field (age group, role): its name, every value's
  /// label, and a person's value. Drives the filter menu.
  final String detailHeader;
  final List<String> detailOptions;
  final String Function(T person) detailOf;

  /// Orders per person id, shown on each card.
  final AsyncValue<Map<String, int>> Function(WidgetRef ref) watchOrderCounts;
  final Widget Function(
    String query,
    ValueChanged<String> onQuery,
    PersonFilter filter,
    ValueChanged<PersonFilter> onFilter,
  )?
  wide;

  @override
  ConsumerState<PeopleListPage<T>> createState() => _PeopleListPageState<T>();
}

class _PeopleListPageState<T extends Person>
    extends ConsumerState<PeopleListPage<T>> {
  String _query = '';
  PersonFilter _filter = const PersonFilter();

  @override
  Widget build(BuildContext context) {
    final wide = widget.wide;
    if (wide != null && isWideLayout(context)) {
      return wide(
        _query,
        (v) => setState(() => _query = v),
        _filter,
        (f) => setState(() => _filter = f),
      );
    }
    final people = widget
        .watch(ref, _query)
        .whenData((l) => _filter.apply(l, widget.detailOf));
    final counts = widget.watchOrderCounts(ref).value ?? const {};
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: const [AccountMenuButton()],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: widget.addLabel,
        onPressed: () => context.push('${widget.basePath}/new'),
        child: const Icon(Icons.person_add_alt_1_outlined),
      ),
      body: ContentWidth(
        child: Column(
          children: [
            SearchField(
              hint: widget.searchHint,
              onChanged: (v) => setState(() => _query = v),
              trailing: PersonFilterButton(
                filter: _filter,
                onChanged: (f) => setState(() => _filter = f),
                detailHeader: widget.detailHeader,
                detailOptions: widget.detailOptions,
              ),
            ),
            Expanded(
              child: people.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('$e')),
                data: (list) => list.isEmpty
                    ? EmptyState(
                        icon: widget.emptyIcon,
                        message: _query.isEmpty && !_filter.active
                            ? 'No ${widget.noun}s yet'
                            : 'No ${widget.noun}s match "$_query"',
                      )
                    : ListView.builder(
                        padding: EdgeInsets.only(
                          bottom: listBottomInset(context),
                        ),
                        // One more than the people: the count heads the list.
                        itemCount: list.length + 1,
                        itemBuilder: (context, i) {
                          if (i == 0) {
                            return Padding(
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
                              child: Text(
                                list.length == 1
                                    ? '1 ${widget.noun}'
                                    : '${list.length} ${widget.noun}s',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            );
                          }
                          final p = list[i - 1];
                          return _PersonCard(
                            index: i - 1,
                            name: p.fullName,
                            title: p.displayName,
                            subtitle: widget.subtitleOf(p),
                            orders: counts[p.id] ?? 0,
                            onTap: () =>
                                context.push('${widget.basePath}/${p.id}'),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One person on the phone list: avatar, name and details, order count.
class _PersonCard extends StatelessWidget {
  const _PersonCard({
    required this.index,
    required this.name,
    required this.title,
    required this.subtitle,
    required this.orders,
    required this.onTap,
  });
  final int index;
  final String name;
  final String title;
  final String subtitle;
  final int orders;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return FadeSlideIn(
      index: index,
      child: Padding(
        padding: listCardMargin,
        child: Pressable(
          onTap: onTap,
          semanticLabel: '$title, $orders orders',
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            decoration: cardDecoration(context),
            child: Row(
              spacing: 12,
              children: [
                InitialAvatar(name, radius: 22),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                          fontFeatures: tabularFigures,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$orders',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFeatures: tabularFigures,
                      ),
                    ),
                    Text(
                      orders == 1 ? 'order' : 'orders',
                      style: theme.textTheme.labelSmall?.copyWith(color: muted),
                    ),
                  ],
                ),
                Icon(Icons.chevron_right_rounded, color: muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

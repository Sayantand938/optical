import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final p = list[i];
                          return ListCard(
                            index: i,
                            child: ListTile(
                              leading: InitialAvatar(p.fullName),
                              title: Text(p.displayName),
                              subtitle: Text(widget.subtitleOf(p)),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () =>
                                  context.push('${widget.basePath}/${p.id}'),
                            ),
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

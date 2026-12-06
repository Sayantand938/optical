import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../people/people.dart';
import '../domain/customer.dart';
import 'customer_providers.dart';

class CustomersPage extends StatelessWidget {
  const CustomersPage({super.key});

  @override
  Widget build(BuildContext context) => PeopleListPage<Customer>(
    title: 'Customers',
    noun: 'customer',
    searchHint: 'Search by name or phone',
    addLabel: 'Add customer',
    emptyIcon: Icons.people_outline,
    basePath: '/customers',
    watch: (ref, q) => ref.watch(customersProvider(q)),
    detailHeader: 'Age group',
    detailOptions: [for (final v in AgeGroup.values) v.label],
    detailOf: (c) => c.ageGroup.label,
    subtitleOf: (c) => '${c.phone1} · ${c.ageGroup.label}',
    watchOrderCounts: (ref) => ref.watch(customerOrderCountsProvider),
    wide: (query, onQuery, filter, onFilter) => WidePeopleView<Customer>(
      title: 'Customers',
      noun: 'customer',
      searchHint: 'Search by name or phone',
      addLabel: 'Add customer',
      basePath: '/customers',
      detailHeader: 'Age group',
      detailOf: (c) => c.ageGroup.label,
      detailOptions: [for (final v in AgeGroup.values) v.label],
      watch: (ref, q) => ref.watch(customersProvider(q)),
      watchOrderCounts: (ref) => ref.watch(customerOrderCountsProvider),
      query: query,
      onQuery: onQuery,
      filter: filter,
      onFilter: onFilter,
    ),
  );
}

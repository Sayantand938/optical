import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../people/people.dart';
import '../domain/consultant.dart';
import 'consultant_providers.dart';

class ConsultantsPage extends StatelessWidget {
  const ConsultantsPage({super.key});

  @override
  Widget build(BuildContext context) => PeopleListPage<Consultant>(
    title: 'Consultants',
    noun: 'consultant',
    searchHint: 'Search by name',
    addLabel: 'Add consultant',
    emptyIcon: Icons.medical_services_outlined,
    basePath: '/consultants',
    watch: (ref, q) => ref.watch(consultantsProvider(q)),
    detailHeader: 'Role',
    detailOptions: [for (final v in ConsultantRole.values) v.label],
    detailOf: (c) => c.role.label,
    subtitleOf: (c) => '${c.phone1} · ${c.role.label}',
    watchOrderCounts: (ref) => ref.watch(consultantOrderCountsProvider),
    wide: (query, onQuery, filter, onFilter) => WidePeopleView<Consultant>(
      title: 'Consultants',
      noun: 'consultant',
      searchHint: 'Search by name',
      addLabel: 'Add consultant',
      basePath: '/consultants',
      detailHeader: 'Role',
      detailOf: (c) => c.role.label,
      detailOptions: [for (final v in ConsultantRole.values) v.label],
      watch: (ref, q) => ref.watch(consultantsProvider(q)),
      watchOrderCounts: (ref) => ref.watch(consultantOrderCountsProvider),
      query: query,
      onQuery: onQuery,
      filter: filter,
      onFilter: onFilter,
    ),
  );
}

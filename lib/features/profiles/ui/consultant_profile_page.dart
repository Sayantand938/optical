import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../consultants/consultants.dart';
import '../../orders/orders.dart';
import 'person_profile_page.dart';
import 'profile_stats.dart';

String _date(DateTime? d) => d == null ? '—' : formatDate(d);

/// What opens when a consultant is tapped in the list.
class ConsultantProfilePage extends StatelessWidget {
  const ConsultantProfilePage({super.key, required this.consultantId});
  final String consultantId;

  @override
  Widget build(BuildContext context) => PersonProfilePage<Consultant>(
    noun: 'consultant',
    id: consultantId,
    basePath: '/consultants',
    lookup: (ref, id) => ref.watch(consultantByIdProvider(id)),
    archive: (ref, id, role) =>
        ref.read(consultantRepositoryProvider).archive(id, role),
    detailHeader: 'Role',
    detailOf: (c) => c.role.label,
    filterFor: (id) => OrderFilter(consultantId: id),
    counterpart: (i) => i.customerName,
    statsFor: (s, revenue) => [
      ProfileStat.count(
        'Orders',
        Icons.receipt_long_outlined,
        s.total,
        s.total == 0 ? 'None yet' : '${s.open} open · ${s.delivered} delivered',
      ),
      ProfileStat.count(
        'Customers',
        Icons.groups_outlined,
        s.people,
        s.people == 1 ? 'Seen 1 customer' : 'Seen ${s.people} customers',
      ),
      if (revenue)
        ProfileStat.count(
          'Total billed',
          Icons.payments_outlined,
          s.billed,
          s.live == 0 ? 'No orders' : 'Avg ${formatInr(s.average)} per order',
          format: formatInr,
        ),
      ProfileStat.text(
        'Last order',
        Icons.event_outlined,
        s.lastOrder == null ? '—' : formatDayMonth(s.lastOrder!),
        s.firstOrder == null
            ? 'No orders yet'
            : 'First: ${_date(s.firstOrder)}',
      ),
    ],
  );
}

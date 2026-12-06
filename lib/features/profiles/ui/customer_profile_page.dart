import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../customers/customers.dart';
import '../../orders/orders.dart';
import 'person_profile_page.dart';
import 'profile_stats.dart';

String _date(DateTime? d) => d == null ? '—' : formatDate(d);

/// What opens when a customer is tapped in the list.
class CustomerProfilePage extends StatelessWidget {
  const CustomerProfilePage({super.key, required this.customerId});
  final String customerId;

  @override
  Widget build(BuildContext context) => PersonProfilePage<Customer>(
    noun: 'customer',
    id: customerId,
    basePath: '/customers',
    lookup: (ref, id) => ref.watch(customerByIdProvider(id)),
    archive: (ref, id, role) =>
        ref.read(customerRepositoryProvider).archive(id, role),
    detailHeader: 'Age group',
    detailOf: (c) => c.ageGroup.label,
    filterFor: (id) => OrderFilter(customerId: id),
    counterpart: (i) =>
        i.consultantName == null ? null : 'With ${i.consultantName}',
    statsFor: (s, revenue) => [
      ProfileStat.count(
        'Orders',
        Icons.receipt_long_outlined,
        s.total,
        s.total == 0 ? 'None yet' : '${s.open} open · ${s.delivered} delivered',
      ),
      if (revenue)
        ProfileStat.count(
          'Total billed',
          Icons.payments_outlined,
          s.billed,
          s.live == 0 ? 'No orders' : 'Avg ${formatInr(s.average)} per order',
          format: formatInr,
        ),
      if (revenue)
        ProfileStat.count(
          'Outstanding',
          Icons.account_balance_wallet_outlined,
          s.outstanding,
          'Paid ${formatInr(s.paid)} so far',
          format: formatInr,
          warn: s.outstanding > 0,
          progress: s.billed == 0 ? 0 : s.paid / s.billed,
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

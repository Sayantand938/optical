import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';
import '../../auth/auth.dart';
import '../domain/order.dart';
import 'order_providers.dart';
import 'orders_phone.dart';
import 'orders_wide.dart';

class OrdersPage extends ConsumerStatefulWidget {
  const OrdersPage({super.key});

  @override
  ConsumerState<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends ConsumerState<OrdersPage> {
  OrderFilter _filter = const OrderFilter();

  @override
  Widget build(BuildContext context) {
    if (isWideLayout(context)) {
      return WideOrdersView(
        filter: _filter,
        onFilter: (f) => setState(() => _filter = f),
      );
    }
    final orders = ref.watch(orderListProvider(_filter));
    final filtered =
        _filter.query.isNotEmpty ||
        _filter.status != null ||
        _filter.overdueOnly;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        actions: const [AccountMenuButton()],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New order',
        onPressed: () => context.push('/orders/new'),
        child: const Icon(Icons.add_rounded),
      ),
      body: ContentWidth(
        child: Column(
          children: [
            SearchField(
              hint: 'Search by order number, name or phone',
              onChanged: (v) =>
                  setState(() => _filter = _filter.copyWith(query: v)),
            ),
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final s in OrderStatus.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterPill(
                        label: s.label,
                        selected: _filter.status == s,
                        onChanged: (on) => setState(
                          () => _filter = _filter.copyWith(
                            status: () => on ? s : null,
                          ),
                        ),
                      ),
                    ),
                  FilterPill(
                    label: 'Overdue',
                    icon: Icons.schedule_rounded,
                    selected: _filter.overdueOnly,
                    onChanged: (on) => setState(
                      () => _filter = _filter.copyWith(overdueOnly: on),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: orders.when(
                loading: () => const PhoneOrderSkeleton(),
                error: (e, _) => Center(child: Text('$e')),
                data: (list) => list.isEmpty
                    ? EmptyState(
                        icon: Icons.receipt_long_outlined,
                        message: filtered ? 'No orders match' : 'No orders yet',
                        actionLabel: filtered ? null : 'Create the first order',
                        onAction: filtered
                            ? null
                            : () => context.push('/orders/new'),
                      )
                    : PhoneOrderList(items: list, filtered: filtered),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

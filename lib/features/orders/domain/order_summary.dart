import '../../../core/core.dart';
import 'order.dart';
import 'order_rules.dart';

/// The numbers shown at the top of the orders page.
class OrderSummary {
  const OrderSummary({
    required this.total,
    required this.open,
    required this.ready,
    required this.overdue,
    required this.outstanding,
    required this.byStatus,
  });

  /// Every order, cancelled included.
  final int total;

  /// Not yet Delivered or Cancelled.
  final int open;
  final int ready;
  final int overdue;

  /// Paise still owed on orders that are not cancelled.
  final int outstanding;

  /// Orders per status.
  final Map<OrderStatus, int> byStatus;

  /// Nothing yet, for while the list is loading.
  static const empty = OrderSummary(
    total: 0,
    open: 0,
    ready: 0,
    overdue: 0,
    outstanding: 0,
    byStatus: {},
  );

  static OrderSummary of(List<OrderListItem> items, DateTime now) {
    var open = 0, ready = 0, overdue = 0, outstanding = 0;
    final byStatus = {for (final s in OrderStatus.values) s: 0};
    for (final i in items) {
      final s = i.order.status;
      byStatus[s] = byStatus[s]! + 1;
      if (s == OrderStatus.cancelled) continue;
      if (s != OrderStatus.delivered) open++;
      if (s == OrderStatus.ready) ready++;
      if (OrderRules.isOverdue(i.order, now)) overdue++;
      if (i.balance > 0) outstanding += i.balance;
    }
    return OrderSummary(
      total: items.length,
      open: open,
      ready: ready,
      overdue: overdue,
      outstanding: outstanding,
      byStatus: byStatus,
    );
  }
}

import '../../orders/orders.dart';
import '../../../core/core.dart';

/// Numbers about one customer's or consultant's orders, for their profile.
/// Cancelled orders count in [total] and [cancelled] but not in the money.
class PersonStats {
  const PersonStats({
    required this.total,
    required this.open,
    required this.delivered,
    required this.cancelled,
    required this.overdue,
    required this.billed,
    required this.paid,
    required this.outstanding,
    required this.people,
    this.firstOrder,
    this.lastOrder,
  });

  final int total;

  /// Not yet Delivered or Cancelled.
  final int open;
  final int delivered;
  final int cancelled;
  final int overdue;

  /// Paise billed and received on orders that are not cancelled.
  final int billed;
  final int paid;

  /// Paise still owed on orders that are not cancelled.
  final int outstanding;

  /// Different customers among the orders (for a consultant).
  final int people;
  final DateTime? firstOrder;
  final DateTime? lastOrder;

  /// Orders that are not cancelled.
  int get live => total - cancelled;

  /// Paise per live order, 0 when there are none.
  int get average => live == 0 ? 0 : billed ~/ live;

  static PersonStats of(List<OrderListItem> items, DateTime now) {
    var open = 0, delivered = 0, cancelled = 0, overdue = 0;
    var billed = 0, paid = 0, outstanding = 0;
    DateTime? first, last;
    final customers = <String>{};
    for (final i in items) {
      final o = i.order;
      customers.add(o.customerId);
      if (first == null || o.orderDate.isBefore(first)) first = o.orderDate;
      if (last == null || o.orderDate.isAfter(last)) last = o.orderDate;
      if (o.status == OrderStatus.cancelled) {
        cancelled++;
        continue;
      }
      billed += o.totalAmount;
      paid += i.paid;
      if (i.balance > 0) outstanding += i.balance;
      if (o.status == OrderStatus.delivered) {
        delivered++;
      } else {
        open++;
      }
      if (OrderRules.isOverdue(o, now)) overdue++;
    }
    return PersonStats(
      total: items.length,
      open: open,
      delivered: delivered,
      cancelled: cancelled,
      overdue: overdue,
      billed: billed,
      paid: paid,
      outstanding: outstanding,
      people: customers.length,
      firstOrder: first,
      lastOrder: last,
    );
  }
}

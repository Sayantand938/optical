import '../../../core/core.dart';
import '../../auth/auth.dart';
import 'order.dart';

/// Pure business rules for orders. No database, no UI.
abstract final class OrderRules {
  /// The normal path an order follows.
  static const chain = [
    OrderStatus.ordered,
    OrderStatus.inLab,
    OrderStatus.ready,
    OrderStatus.delivered,
  ];

  /// Total minus the sum of payments. Computed, never stored.
  static int balance(int total, Iterable<int> payments) =>
      total - payments.fold(0, (a, b) => a + b);

  static OrderStatus? next(OrderStatus s) {
    final i = chain.indexOf(s);
    return (i < 0 || i == chain.length - 1) ? null : chain[i + 1];
  }

  static OrderStatus? previous(OrderStatus s) {
    final i = chain.indexOf(s);
    return i <= 0 ? null : chain[i - 1];
  }

  /// Why [role] may not move an order from [from] to [to], or null if it may.
  static String? transitionError(
    OrderStatus from,
    OrderStatus to,
    UserRole role,
  ) {
    final perms = Permissions(role);
    if (from == to) return 'The order is already ${from.label}';
    if (from == OrderStatus.cancelled) return 'A cancelled order cannot change';
    if (to == OrderStatus.cancelled) {
      if (from == OrderStatus.delivered && !perms.canEditDeliveredOrder) {
        return 'Only the Owner can cancel a delivered order';
      }
      return null;
    }
    if (from == OrderStatus.delivered && !perms.canEditDeliveredOrder) {
      return 'Delivered orders are read-only for Staff';
    }
    final f = chain.indexOf(from);
    final t = chain.indexOf(to);
    if (t == f + 1) return null;
    if (t < f) {
      return perms.canMoveStatusBackwards
          ? null
          : 'Only the Owner can move an order backwards';
    }
    return 'Move forward one step at a time';
  }

  static bool canTransition(OrderStatus from, OrderStatus to, UserRole role) =>
      transitionError(from, to, role) == null;

  /// Editing dates and total. Cancelled is terminal; Delivered is Owner-only.
  static bool canEdit(OrderStatus status, UserRole role) {
    if (status == OrderStatus.cancelled) return false;
    if (status == OrderStatus.delivered) {
      return Permissions(role).canEditDeliveredOrder;
    }
    return true;
  }

  /// Recording payments. A cancelled order's ledger stays as it is.
  static bool canRecordPayment(OrderStatus status) =>
      status != OrderStatus.cancelled;

  /// Statuses in which a missed promised date counts as overdue. The orders
  /// list filter builds its SQL from this set, so the two cannot drift apart.
  static const overdueStatuses = {OrderStatus.ordered, OrderStatus.inLab};

  /// Past the promised date and not yet Ready, Delivered or Cancelled.
  static bool isOverdue(Order o, DateTime now) {
    final promised = o.promisedDate;
    if (promised == null) return false;
    if (!overdueStatuses.contains(o.status)) return false;
    return dateOnly(promised).isBefore(dateOnly(now));
  }

  /// Error text if delivery on [at] would be before the order was placed.
  static String? deliveredAtError(DateTime at, DateTime orderDate) =>
      dateOnly(at).isBefore(dateOnly(orderDate))
      ? 'The delivery date cannot be before the order date'
      : null;

  /// Error text if [total] cannot hold [paid] already received, else null.
  static String? totalError(int total, int paid) {
    if (total <= 0) return 'Total must be more than zero';
    if (total < paid) return 'Total cannot be less than the payments received';
    return null;
  }

  /// Error text if adding [amount] to [alreadyPaid] would exceed [total].
  static String? paymentError(int amount, int alreadyPaid, int total) {
    if (amount <= 0) return 'Amount must be more than zero';
    if (alreadyPaid + amount > total) return 'Payments cannot exceed the total';
    return null;
  }
}

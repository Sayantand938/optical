import '../../../core/core.dart';
import 'order.dart';
import 'order_rules.dart';

/// What the "Promised" column shows: the date, and a line under it that says
/// where the order stands against it.
class DueLabel {
  const DueLabel(this.main, {this.sub, this.late = false});
  final String main;
  final String? sub;

  /// Past the promised date and still not ready. Drawn in the warning colour.
  final bool late;
}

String _days(int n) => n == 1 ? '1 day' : '$n days';

DueLabel dueLabel(Order o, DateTime now) {
  if (o.status == OrderStatus.cancelled) return const DueLabel('—');
  final promised = o.promisedDate;
  final date = promised == null ? 'Not set' : formatDayMonth(promised);

  switch (o.status) {
    case OrderStatus.delivered:
      final at = o.deliveredAt;
      return DueLabel(
        date,
        sub: at == null ? 'Delivered' : 'Delivered ${formatDayMonth(at)}',
      );
    case OrderStatus.ready:
      return DueLabel(date, sub: 'Ready to collect');
    case OrderStatus.ordered || OrderStatus.inLab:
      if (promised == null) return DueLabel(date);
      final diff = dateOnly(promised).difference(dateOnly(now)).inDays;
      if (OrderRules.isOverdue(o, now)) {
        return DueLabel(date, sub: '${_days(-diff)} overdue', late: true);
      }
      return DueLabel(date, sub: diff == 0 ? 'Due today' : 'in ${_days(diff)}');
    case OrderStatus.cancelled:
      return const DueLabel('—');
  }
}

/// What the "Payment" column shows.
class PaymentLabel {
  const PaymentLabel({
    required this.headline,
    required this.detail,
    required this.fraction,
    required this.owing,
    required this.settled,
  });

  /// "Balance ₹4,800", "Paid in full" or "Cancelled".
  final String headline;

  /// "₹2,000 of ₹6,800 paid", or the total when nothing is owed.
  final String detail;

  /// Paid share of the total, 0 to 1.
  final double fraction;

  /// Money is still due.
  final bool owing;

  /// Nothing due and the order is not cancelled.
  final bool settled;
}

PaymentLabel paymentLabel(Order o, int paid) {
  final total = o.totalAmount;
  final fraction = total <= 0 ? 0.0 : (paid / total).clamp(0.0, 1.0);
  if (o.status == OrderStatus.cancelled) {
    return PaymentLabel(
      headline: 'Cancelled',
      detail: '${formatInr(paid)} paid',
      fraction: fraction,
      owing: false,
      settled: false,
    );
  }
  final balance = total - paid;
  if (balance <= 0) {
    return PaymentLabel(
      headline: 'Paid in full',
      detail: formatInr(total),
      fraction: 1,
      owing: false,
      settled: true,
    );
  }
  return PaymentLabel(
    headline: 'Balance ${formatInr(balance)}',
    detail: '${formatInr(paid)} of ${formatInr(total)} paid',
    fraction: fraction,
    owing: true,
    settled: false,
  );
}

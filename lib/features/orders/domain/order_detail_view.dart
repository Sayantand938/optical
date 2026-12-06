import '../../../core/core.dart';
import '../../consultants/consultants.dart';
import '../../customers/customers.dart';
import 'order.dart';
import 'order_labels.dart';
import 'order_rules.dart';

/// Everything the order page shows about one order, worked out once: the
/// order and its payments, who it is for, and the figures every part of the
/// page needs (money, overdue, the promised-date label).
class OrderDetailView with ValueEquality {
  OrderDetailView({
    required this.detail,
    required this.today,
    this.customer,
    this.consultant,
  }) : paid = detail.paid,
       balance = detail.balance,
       overdue = OrderRules.isOverdue(detail.order, today),
       due = dueLabel(detail.order, today);

  final OrderDetail detail;

  /// Null until loaded (or if the record is gone).
  final Customer? customer;

  /// Null when the order has no consultant, or until loaded.
  final Consultant? consultant;

  /// The date the labels were worked out for.
  final DateTime today;

  /// Paise received so far.
  final int paid;

  /// Paise still owed (negative when overpaid).
  final int balance;

  /// Past the promised date and still not ready.
  final bool overdue;

  /// The promised date and where the order stands against it.
  final DueLabel due;

  Order get order => detail.order;
  List<Payment> get payments => detail.payments;

  bool get cancelled => order.status == OrderStatus.cancelled;

  /// Nothing left to pay on an order that is still live.
  bool get settled => !cancelled && balance <= 0;

  /// Paid share of the total (not capped; the bar clamps it).
  double get paidFraction =>
      order.totalAmount == 0 ? 0.0 : paid / order.totalAmount;

  @override
  List<Object?> get props => [detail, customer, consultant, today];
}

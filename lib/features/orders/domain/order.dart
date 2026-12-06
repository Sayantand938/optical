import '../../../core/core.dart';

class Order with ValueEquality {
  const Order({
    required this.id,
    required this.number,
    required this.customerId,
    this.consultantId,
    required this.orderDate,
    this.promisedDate,
    required this.status,
    this.deliveredAt,
    required this.totalAmount,
  });

  final String id;
  final int number;
  final String customerId;
  final String? consultantId;
  final DateTime orderDate;
  final DateTime? promisedDate;
  final OrderStatus status;
  final DateTime? deliveredAt;

  /// Paise.
  final int totalAmount;

  /// Shown to people, e.g. `ORD-0042`. The UUID [id] is the real identity.
  String get code => formatOrderNumber(number);

  @override
  List<Object?> get props => [
    id,
    number,
    customerId,
    consultantId,
    orderDate,
    promisedDate,
    status,
    deliveredAt,
    totalAmount,
  ];
}

String formatOrderNumber(int number) =>
    'ORD-${number.toString().padLeft(4, '0')}';

class Payment with ValueEquality {
  const Payment({
    required this.id,
    required this.orderId,
    required this.amount,
    required this.paidAt,
    required this.method,
    required this.receivedBy,
  });

  final String id;
  final String orderId;

  /// Paise.
  final int amount;
  final DateTime paidAt;
  final PaymentMethod method;

  /// User id. Users are never deleted, so this always resolves.
  final String receivedBy;

  @override
  List<Object?> get props => [id, orderId, amount, paidAt, method, receivedBy];
}

/// What the user enters when recording a payment.
class PaymentDraft {
  const PaymentDraft({
    required this.amount,
    required this.paidAt,
    required this.method,
  });
  final int amount;
  final DateTime paidAt;
  final PaymentMethod method;
}

class OrderDetail with ValueEquality {
  const OrderDetail({required this.order, required this.payments});
  final Order order;
  final List<Payment> payments;

  int get paid => payments.fold(0, (sum, p) => sum + p.amount);
  int get balance => order.totalAmount - paid;

  @override
  List<Object?> get props => [order, payments];
}

/// One row of the orders list.
class OrderListItem with ValueEquality {
  const OrderListItem({
    required this.order,
    required this.customerName,
    required this.customerPhone,
    required this.paid,
    this.consultantName,
  });
  final Order order;
  final String customerName;
  final String customerPhone;
  final int paid;

  /// Null when the order has no consultant.
  final String? consultantName;

  int get balance => order.totalAmount - paid;

  @override
  List<Object?> get props => [
    order,
    customerName,
    customerPhone,
    paid,
    consultantName,
  ];
}

class OrderFilter {
  const OrderFilter({
    this.query = '',
    this.status,
    this.overdueOnly = false,
    this.customerId,
    this.consultantId,
  });
  final String query;
  final OrderStatus? status;
  final bool overdueOnly;

  /// Only this customer's (or consultant's) orders, for their profile page.
  final String? customerId;
  final String? consultantId;

  OrderFilter copyWith({
    String? query,
    OrderStatus? Function()? status,
    bool? overdueOnly,
  }) => OrderFilter(
    query: query ?? this.query,
    status: status != null ? status() : this.status,
    overdueOnly: overdueOnly ?? this.overdueOnly,
    customerId: customerId,
    consultantId: consultantId,
  );

  @override
  bool operator ==(Object other) =>
      other is OrderFilter &&
      other.query == query &&
      other.status == status &&
      other.overdueOnly == overdueOnly &&
      other.customerId == customerId &&
      other.consultantId == consultantId;

  @override
  int get hashCode =>
      Object.hash(query, status, overdueOnly, customerId, consultantId);
}

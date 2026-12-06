import '../../../core/core.dart';
import 'prescription.dart';

/// An unfinished new order: what the wizard had collected when it was left.
/// Holds ids and the text as typed, not records, so it stays valid if a
/// customer is edited meanwhile.
class OrderDraft {
  const OrderDraft({
    required this.step,
    this.customerId,
    this.consultantId,
    required this.orderDate,
    this.promisedDate,
    required this.status,
    this.total = '',
    this.payment = '',
    this.orderNumber = '',
    required this.method,
    required this.paymentDate,
    this.prescription,
  });

  final int step;
  final String? customerId;
  final String? consultantId;
  final DateTime orderDate;
  final DateTime? promisedDate;
  final OrderStatus status;

  /// The amount fields as typed.
  final String total;
  final String payment;

  /// The shop order id as typed; blank means "the next number".
  final String orderNumber;
  final PaymentMethod method;
  final DateTime paymentDate;

  /// The eye test as filled in so far; null if the step was never touched.
  final Prescription? prescription;

  /// Nothing worth keeping: no one picked, nothing typed.
  bool get isEmpty =>
      customerId == null &&
      consultantId == null &&
      promisedDate == null &&
      total.trim().isEmpty &&
      payment.trim().isEmpty &&
      (prescription == null || prescription!.isEmpty);

  Map<String, Object?> toJson() => {
    'step': step,
    'customerId': customerId,
    'consultantId': consultantId,
    'orderDate': _day(orderDate),
    'promisedDate': promisedDate == null ? null : _day(promisedDate!),
    'status': status.name,
    'total': total,
    'payment': payment,
    'orderNumber': orderNumber,
    'method': method.name,
    'paymentDate': _day(paymentDate),
    if (prescription != null && !prescription!.isEmpty)
      'prescription': prescription!.toJson(),
  };

  /// Null if [json] is not a draft this version understands.
  static OrderDraft? fromJson(Map<String, Object?> json) {
    try {
      return OrderDraft(
        step: json['step'] as int,
        customerId: json['customerId'] as String?,
        consultantId: json['consultantId'] as String?,
        orderDate: DateTime.parse(json['orderDate'] as String),
        promisedDate: json['promisedDate'] == null
            ? null
            : DateTime.parse(json['promisedDate'] as String),
        status: OrderStatus.values.byName(json['status'] as String),
        total: json['total'] as String,
        payment: json['payment'] as String,
        // Absent in drafts saved before the field existed.
        orderNumber: json['orderNumber'] as String? ?? '',
        method: PaymentMethod.values.byName(json['method'] as String),
        paymentDate: DateTime.parse(json['paymentDate'] as String),
        // Absent in drafts saved before prescriptions existed.
        prescription: json['prescription'] == null
            ? null
            : Prescription.fromJson(
                (json['prescription'] as Map).cast<String, Object?>(),
              ),
      );
    } catch (_) {
      return null;
    }
  }

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

/// Where the draft lives between visits to the wizard.
abstract interface class OrderDraftStore {
  OrderDraft? read();

  /// An empty draft clears the store instead.
  Future<void> write(OrderDraft draft);
  Future<void> clear();
}

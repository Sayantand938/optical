import 'dart:typed_data';

import '../../../core/core.dart';
import '../../settings/settings.dart';
import 'order.dart';
import 'prescription.dart';

/// Everything an invoice shows, gathered so rendering needs no database and
/// no providers. The orders have no line items yet, so the invoice bills the
/// order as one amount.
class InvoiceData {
  const InvoiceData({
    required this.shop,
    required this.order,
    required this.customerName,
    this.customerPhone = '',
    this.customerAddress = '',
    this.consultantName,
    required this.payments,
    required this.issuedOn,
    this.prescription,
  });

  final ShopDetails shop;
  final Order order;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final String? consultantName;
  final List<Payment> payments;
  final DateTime issuedOn;

  /// Printed under the payments when given.
  final Prescription? prescription;

  int get total => order.totalAmount;
  int get paid => payments.fold(0, (sum, p) => sum + p.amount);
  int get balance => total - paid;

  bool get cancelled => order.status == OrderStatus.cancelled;

  /// Nothing left to pay on an order that still stands.
  bool get settled => !cancelled && balance <= 0;

  /// `Invoice-ORD-0042.pdf`: the name a shared or saved file gets.
  String get fileName => 'Invoice-${order.code}.pdf';

  InvoiceData withPrescription(Prescription? value) => InvoiceData(
    shop: shop,
    order: order,
    customerName: customerName,
    customerPhone: customerPhone,
    customerAddress: customerAddress,
    consultantName: consultantName,
    payments: payments,
    issuedOn: issuedOn,
    prescription: value,
  );
}

/// Turns an [InvoiceData] into a PDF.
abstract interface class InvoiceRenderer {
  Future<Uint8List> render(InvoiceData invoice);
}

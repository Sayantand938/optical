import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/orders/data/pdf_invoice_renderer.dart';
import 'package:optical/features/orders/orders.dart';
import 'package:optical/features/settings/settings.dart';

Future<ByteData> _fromDisk(String asset) async =>
    ByteData.sublistView(File(asset).readAsBytesSync());

Order _order({OrderStatus status = OrderStatus.ready, int total = 1234550}) =>
    Order(
      id: 'o1',
      number: 42,
      customerId: 'c1',
      orderDate: DateTime(2026, 12, 1),
      promisedDate: DateTime(2026, 12, 8),
      status: status,
      totalAmount: total,
    );

Payment _pay(int amount) => Payment(
  id: 'p$amount',
  orderId: 'o1',
  amount: amount,
  paidAt: DateTime(2026, 12, 2),
  method: PaymentMethod.upi,
  receivedBy: 'u1',
);

InvoiceData _data({
  Order? order,
  List<Payment> payments = const [],
  Prescription? prescription,
  ShopDetails shop = const ShopDetails(),
}) => InvoiceData(
  shop: shop,
  order: order ?? _order(),
  customerName: 'Mr Ravi Kumar',
  customerPhone: '9876543210',
  customerAddress: '12 MG Road, Bengaluru',
  consultantName: 'Dr Meera Iyer',
  payments: payments,
  issuedOn: DateTime(2026, 12, 6),
  prescription: prescription,
);

void main() {
  final renderer = PdfInvoiceRenderer(loadAsset: _fromDisk);

  test('figures: balance, settled and cancelled', () {
    final part = _data(payments: [_pay(500000), _pay(100000)]);
    expect(part.paid, 600000);
    expect(part.balance, 634550);
    expect(part.settled, isFalse);

    expect(_data(payments: [_pay(1234550)]).settled, isTrue);
    final cancelled = _data(
      order: _order(status: OrderStatus.cancelled),
      payments: [_pay(1234550)],
    );
    expect(cancelled.cancelled, isTrue);
    expect(cancelled.settled, isFalse);
    expect(part.fileName, 'Invoice-ORD-0042.pdf');
  });

  test('renders a PDF for an order with nothing else set', () async {
    final bytes = await renderer.render(_data());
    expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    expect(bytes.length, greaterThan(2000));
  });

  test('renders shop, payments and a full prescription', () async {
    final bytes = await renderer.render(
      _data(
        shop: const ShopDetails(
          name: 'Clear Vision Opticals',
          description: 'Eye care and eyewear',
          phone: '9000000000',
          email: 'hello@clearvision.example',
          address: '3 Brigade Road, Bengaluru 560001',
          gstin: '29ABCDE1234F1Z5',
        ),
        payments: [_pay(500000), _pay(100000)],
        prescription: Prescription(
          date: DateTime(2026, 12, 1),
          right: const EyePrescription(
            sph: -125,
            cyl: -50,
            axis: 90,
            va: '6/6',
            addition: 200,
            nearVa: 'N6',
          ),
          left: const EyePrescription(sph: -100),
          pdRight: 315,
          pdLeft: 320,
          medicine: 'Lubricant eye drops',
          notes: 'Review in six months',
        ),
      ),
    );
    expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    // Optional output for a look at the page: INVOICE_SAMPLE=/path/out.pdf
    final sample = Platform.environment['INVOICE_SAMPLE'];
    if (sample != null) File(sample).writeAsBytesSync(bytes);
  });
}

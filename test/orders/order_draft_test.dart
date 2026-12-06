import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/orders/data/prefs_order_draft_store.dart';
import 'package:optical/features/orders/orders.dart';
import 'package:shared_preferences/shared_preferences.dart';

OrderDraft _draft({String? customerId = 'c1', String total = '5000'}) =>
    OrderDraft(
      step: 3,
      customerId: customerId,
      consultantId: 'k1',
      orderDate: DateTime(2026, 12, 6),
      promisedDate: DateTime(2026, 12, 13),
      status: OrderStatus.inLab,
      total: total,
      payment: '2000',
      orderNumber: '10023',
      method: PaymentMethod.upi,
      paymentDate: DateTime(2026, 12, 7),
    );

void main() {
  test('survives a round trip through JSON', () {
    final back = OrderDraft.fromJson(
      (jsonDecode(jsonEncode(_draft().toJson())) as Map)
          .cast<String, Object?>(),
    )!;
    expect(back.step, 3);
    expect(back.customerId, 'c1');
    expect(back.consultantId, 'k1');
    expect(back.orderDate, DateTime(2026, 12, 6));
    expect(back.promisedDate, DateTime(2026, 12, 13));
    expect(back.status, OrderStatus.inLab);
    expect(back.total, '5000');
    expect(back.payment, '2000');
    expect(back.orderNumber, '10023');
    expect(back.method, PaymentMethod.upi);
    expect(back.paymentDate, DateTime(2026, 12, 7));
  });

  test('a draft it cannot read is ignored, not a crash', () {
    expect(OrderDraft.fromJson({'step': 'x'}), isNull);
    expect(OrderDraft.fromJson({}), isNull);
  });

  test('nothing picked or typed counts as empty', () {
    final empty = OrderDraft(
      step: 0,
      orderDate: DateTime(2026, 12, 6),
      status: OrderStatus.ordered,
      method: PaymentMethod.cash,
      paymentDate: DateTime(2026, 12, 6),
    );
    expect(empty.isEmpty, isTrue);
    expect(_draft().isEmpty, isFalse);
  });

  group('PrefsOrderDraftStore', () {
    late PrefsOrderDraftStore store;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      store = PrefsOrderDraftStore(await SharedPreferences.getInstance());
    });

    test('writes, reads back and clears', () async {
      expect(store.read(), isNull);
      await store.write(_draft());
      expect(store.read()?.total, '5000');
      await store.clear();
      expect(store.read(), isNull);
    });

    test('writing an empty draft clears the saved one', () async {
      await store.write(_draft());
      await store.write(
        OrderDraft(
          step: 0,
          orderDate: DateTime(2026, 12, 6),
          status: OrderStatus.ordered,
          method: PaymentMethod.cash,
          paymentDate: DateTime(2026, 12, 6),
        ),
      );
      expect(store.read(), isNull);
    });

    test('corrupt stored text reads as no draft', () async {
      SharedPreferences.setMockInitialValues({
        StorageKeys.orderDraft: 'not json',
      });
      final bad = PrefsOrderDraftStore(await SharedPreferences.getInstance());
      expect(bad.read(), isNull);
    });
  });
}

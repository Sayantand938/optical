import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/orders/orders.dart';

void main() {
  final day = DateTime(2026, 12, 6);

  test('powers read as people write them', () {
    expect(formatPower(125), '+1.25');
    expect(formatPower(-250), '-2.50');
    expect(formatPower(-25), '-0.25');
    expect(formatPower(0), '0.00');
    expect(formatPd(630), '63');
    expect(formatPd(315), '31.5');
  });

  test('near follows distance + addition; cylinder and axis carry over', () {
    const eye = EyePrescription(sph: -150, cyl: -75, axis: 90, addition: 200);
    expect(eye.nearSph, 50);
    expect(eye.nearCyl, -75);
    expect(eye.nearAxis, 90);
  });

  test('near is blank without an addition, or without a distance sphere', () {
    const noAdd = EyePrescription(sph: -150, cyl: -75, axis: 90);
    expect(noAdd.nearSph, isNull);
    expect(noAdd.nearCyl, isNull);
    expect(noAdd.nearAxis, isNull);
    expect(const EyePrescription(addition: 200).nearSph, isNull);
  });

  test('set changes one cell and null clears it', () {
    final eye = const EyePrescription()
        .set(RxField.sph, -100)
        .set(RxField.va, '6/6');
    expect(eye.sph, -100);
    expect(eye.va, '6/6');
    expect(eye.set(RxField.sph, null).sph, isNull);
    expect(eye.set(RxField.sph, null).va, '6/6');
    expect(eye.isEmpty, isFalse);
    expect(eye.set(RxField.sph, null).set(RxField.va, null).isEmpty, isTrue);
  });

  test('the PD total is worked out from both eyes, else the picked one', () {
    var rx = Prescription.blank(day).copyWith(pdTotal: () => 640);
    expect(rx.pdTotalShown, 640);
    expect(rx.pdTotalDerived, isFalse);

    rx = rx.copyWith(pdRight: () => 315);
    expect(rx.pdTotalShown, 640); // one eye is not enough
    rx = rx.copyWith(pdLeft: () => 320);
    expect(rx.pdTotalShown, 635);
    expect(rx.pdTotalDerived, isTrue);
    // What gets stored has the worked-out total.
    expect(rx.normalized().pdTotal, 635);
  });

  test('empty means nothing worth saving; the date alone does not count', () {
    expect(Prescription.blank(day).isEmpty, isTrue);
    expect(Prescription.blank(day).copyWith(medicine: '  ').isEmpty, isTrue);
    expect(Prescription.blank(day).copyWith(notes: 'x').isEmpty, isFalse);
    expect(
      Prescription.blank(day)
          .copyWith(right: const EyePrescription(clVa: '6/9'))
          .isEmpty,
      isFalse,
    );
  });

  test('brief shows the distance spheres', () {
    expect(Prescription.blank(day).brief, isNull);
    final rx = Prescription.blank(day).copyWith(
      right: const EyePrescription(sph: -125),
      left: const EyePrescription(sph: 50),
    );
    expect(rx.brief, 'R -1.25   L +0.50');
  });

  test('survives a round trip through JSON', () {
    final rx = Prescription(
      date: day,
      right: const EyePrescription(
        sph: -125,
        cyl: -50,
        axis: 180,
        va: '6/6',
        nearVa: 'N6',
        addition: 150,
        clSph: -100,
      ),
      left: const EyePrescription(sph: 75, clVa: '6/9'),
      pdRight: 315,
      pdTotal: 640,
      medicine: 'Drops',
      notes: 'Review in 6 months',
    );
    final back = Prescription.fromJson(
      (jsonDecode(jsonEncode(rx.toJson())) as Map).cast<String, Object?>(),
    );
    expect(back.date, day);
    expect(back.right, rx.right);
    expect(back.left, rx.left);
    expect(back.pdRight, 315);
    expect(back.pdLeft, isNull);
    expect(back.pdTotal, 640);
    expect(back.medicine, 'Drops');
    expect(back.notes, 'Review in 6 months');
  });

  test(
    'a draft carries its prescription, and one with only that is not empty',
    () {
      final draft = OrderDraft(
        step: 3,
        orderDate: day,
        status: OrderStatus.ordered,
        method: PaymentMethod.cash,
        paymentDate: day,
        prescription: Prescription.blank(day)
            .copyWith(right: const EyePrescription(sph: -100)),
      );
      expect(draft.isEmpty, isFalse);
      final back = OrderDraft.fromJson(
        (jsonDecode(jsonEncode(draft.toJson())) as Map).cast<String, Object?>(),
      )!;
      expect(back.prescription?.right.sph, -100);
    },
  );
}

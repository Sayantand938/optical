import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/auth/auth.dart';
import 'package:optical/features/consultants/consultants.dart';
import 'package:optical/features/customers/customers.dart';
import 'package:optical/features/orders/orders.dart';
import 'package:optical/features/orders/ui/order_wizard_controller.dart';

import '../support/memory_draft_store.dart';

const _user = AppUser(
  id: 'u1',
  username: 'staff',
  displayName: 'Staff',
  role: UserRole.staff,
  isActive: true,
);

const _ravi = Customer(
  id: 'c1',
  salutation: Salutation.mr,
  fullName: 'Ravi Kumar',
  phone1: '9876543210',
  ageGroup: AgeGroup.adult,
);

const _asha = Consultant(
  id: 'k1',
  salutation: Salutation.ms,
  fullName: 'Asha Rao',
  phone1: '9000000000',
  role: ConsultantRole.optometrist,
);

class _FakeCustomers extends Fake implements CustomerRepository {
  @override
  Future<Customer?> getById(String id) async => id == _ravi.id ? _ravi : null;
}

class _FakeConsultants extends Fake implements ConsultantRepository {
  @override
  Future<Consultant?> getById(String id) async => id == _asha.id ? _asha : null;
}

class _FakeOrders extends Fake implements OrderRepository {
  int next = 7;
  Object? failWith;
  Map<String, Object?>? created;
  Prescription? createdPrescription;

  @override
  Future<int> nextNumber() async => next;

  @override
  Future<Order> create({
    int? number,
    required String customerId,
    String? consultantId,
    required DateTime orderDate,
    DateTime? promisedDate,
    required OrderStatus status,
    required int totalAmount,
    PaymentDraft? firstPayment,
    Prescription? prescription,
    required String receivedBy,
  }) async {
    if (failWith != null) throw failWith!;
    createdPrescription = prescription;
    created = {
      'number': number,
      'customerId': customerId,
      'consultantId': consultantId,
      'orderDate': orderDate,
      'promisedDate': promisedDate,
      'status': status,
      'total': totalAmount,
      'payment': firstPayment?.amount,
      'method': firstPayment?.method,
      'receivedBy': receivedBy,
    };
    return Order(
      id: 'o1',
      number: number ?? next,
      customerId: customerId,
      orderDate: orderDate,
      status: status,
      totalAmount: totalAmount,
    );
  }
}

final _today = DateTime(2026, 12, 6);
final _rx = Prescription(date: _today, right: const EyePrescription(sph: 125));

void main() {
  late _FakeOrders orders;
  late MemoryDraftStore drafts;
  late ProviderContainer container;

  setUp(() {
    orders = _FakeOrders();
    drafts = MemoryDraftStore();
    container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 6, 15, 30)),
        currentUserProvider.overrideWithValue(_user),
        customerRepositoryProvider.overrideWithValue(_FakeCustomers()),
        consultantRepositoryProvider.overrideWithValue(_FakeConsultants()),
        orderRepositoryProvider.overrideWithValue(orders),
        orderDraftStoreProvider.overrideWithValue(drafts),
      ],
    );
    addTearDown(container.dispose);
    // The provider is auto-disposed: hold it open for the test.
    container.listen(orderWizardProvider, (_, _) {});
  });

  OrderWizardController wizard() =>
      container.read(orderWizardProvider.notifier);
  WizardState state() => container.read(orderWizardProvider);

  Future<void> open() async {
    await wizard().restore();
  }

  /// Moves to [step], filling in what the earlier steps need.
  void goTo(int step) {
    wizard().selectCustomer(_ravi);
    while (state().step < step) {
      if (state().step == 4) {
        wizard().setTotal('5000');
      }
      wizard().next();
    }
  }

  group('opening', () {
    test(
      'a fresh wizard is dated today and suggests the next number',
      () async {
        expect(state().ready, isFalse);
        await open();
        expect(state().ready, isTrue);
        expect(state().restored, isFalse);
        expect(state().orderDate, _today);
        expect(state().paymentDate, _today);
        expect(state().nextNumber, 7);
        expect(state().orderNumber, '7');
        expect(state().step, 0);
        // Nothing entered: nothing to keep.
        expect(state().hasDraft, isFalse);
        expect(drafts.read(), isNull);
      },
    );

    test('works without a number suggestion', () async {
      final failing = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(() => _today),
          orderRepositoryProvider.overrideWithValue(_NoNumberOrders()),
          orderDraftStoreProvider.overrideWithValue(drafts),
        ],
      );
      addTearDown(failing.dispose);
      failing.listen(orderWizardProvider, (_, _) {});
      await failing.read(orderWizardProvider.notifier).restore();
      expect(failing.read(orderWizardProvider).ready, isTrue);
      expect(failing.read(orderWizardProvider).orderNumber, '');
    });

    test('puts a saved draft back and says so', () async {
      await drafts.write(
        OrderDraft(
          step: 4,
          customerId: 'c1',
          consultantId: 'k1',
          orderDate: DateTime(2026, 12, 1),
          promisedDate: DateTime(2026, 12, 8),
          status: OrderStatus.inLab,
          total: '4200',
          payment: '1000',
          orderNumber: '55',
          method: PaymentMethod.upi,
          paymentDate: DateTime(2026, 12, 2),
        ),
      );
      await open();
      final s = state();
      expect(s.ready, isTrue);
      expect(s.restored, isTrue);
      expect(s.step, 4);
      expect(s.customer, _ravi);
      expect(s.consultant, _asha);
      expect(s.orderDate, DateTime(2026, 12, 1));
      expect(s.promisedDate, DateTime(2026, 12, 8));
      expect(s.status, OrderStatus.inLab);
      expect(s.total, '4200');
      expect(s.payment, '1000');
      expect(s.orderNumber, '55');
      expect(s.method, PaymentMethod.upi);
      expect(s.paymentDate, DateTime(2026, 12, 2));
      expect(s.nextNumber, 7);
      expect(s.epoch, greaterThan(0));
    });

    test('a draft whose customer is gone starts over at step one', () async {
      await drafts.write(
        OrderDraft(
          step: 3,
          customerId: 'gone',
          orderDate: _today,
          status: OrderStatus.ordered,
          total: '100',
          method: PaymentMethod.cash,
          paymentDate: _today,
        ),
      );
      await open();
      expect(state().customer, isNull);
      expect(state().step, 0);
      expect(state().total, '100');
    });

    test(
      'a draft status a new order cannot start in becomes ordered',
      () async {
        await drafts.write(
          OrderDraft(
            step: 0,
            customerId: 'c1',
            orderDate: _today,
            status: OrderStatus.delivered,
            method: PaymentMethod.cash,
            paymentDate: _today,
          ),
        );
        await open();
        expect(state().status, OrderStatus.ordered);
      },
    );

    test('a blank order number in the draft keeps the suggestion', () async {
      await drafts.write(
        OrderDraft(
          step: 0,
          customerId: 'c1',
          orderDate: _today,
          status: OrderStatus.ordered,
          method: PaymentMethod.cash,
          paymentDate: _today,
        ),
      );
      await open();
      expect(state().orderNumber, '7');
    });
  });

  group('the draft', () {
    test('every change is written, so nothing is lost', () async {
      await open();
      wizard().selectCustomer(_ravi);
      expect(drafts.read()?.customerId, 'c1');
      wizard().next();
      expect(drafts.read()?.step, 1);
      wizard().selectConsultant(_asha);
      expect(drafts.read()?.consultantId, 'k1');
      wizard().setTotal('4200');
      expect(drafts.read()?.total, '4200');
      wizard().setStatus(OrderStatus.ready);
      expect(drafts.read()?.status, OrderStatus.ready);
      wizard().setPrescription(_rx);
      expect(drafts.read()?.prescription?.right.sph, 125);
    });

    test('nothing is written before the wizard is ready', () async {
      wizard().setTotal('100');
      expect(drafts.read(), isNull);
    });

    test('an emptied draft leaves nothing stored', () async {
      await open();
      wizard().setTotal('100');
      expect(drafts.read(), isNotNull);
      wizard().setTotal('');
      expect(drafts.read(), isNull);
    });

    test('discard clears the store and starts again', () async {
      await open();
      goTo(2);
      wizard().setOrderNumber('99');
      wizard().setTotal('100');
      final epoch = state().epoch;
      await wizard().discard();
      final s = state();
      expect(drafts.read(), isNull);
      expect(s.step, 0);
      expect(s.customer, isNull);
      expect(s.total, '');
      expect(s.orderNumber, '7');
      expect(s.ready, isTrue);
      expect(s.restored, isFalse);
      expect(s.epoch, greaterThan(epoch));
      expect(s.hasDraft, isFalse);
    });

    test('dismissing the restored note hides it', () async {
      await drafts.write(
        OrderDraft(
          step: 0,
          customerId: 'c1',
          orderDate: _today,
          status: OrderStatus.ordered,
          method: PaymentMethod.cash,
          paymentDate: _today,
        ),
      );
      await open();
      expect(state().restored, isTrue);
      wizard().dismissRestoredNote();
      expect(state().restored, isFalse);
    });
  });

  group('moving between steps', () {
    test('step one needs a customer, shown inline', () async {
      await open();
      wizard().next();
      expect(state().step, 0);
      expect(state().stepError, 'Pick or add a customer to continue');
      wizard().selectCustomer(_ravi);
      expect(state().stepError, isNull);
      wizard().next();
      expect(state().step, 1);
    });

    test('the consultant is optional', () async {
      await open();
      goTo(1);
      wizard().next();
      expect(state().step, 2);
      expect(state().consultant, isNull);
    });

    test('a promised date before the order date is refused', () async {
      await open();
      goTo(2);
      wizard().setPromisedDate(DateTime(2026, 12, 1));
      wizard().next();
      expect(state().step, 2);
      expect(state().promisedError, 'Must not be before the order date');
      // Editing the date clears the message.
      wizard().setPromisedDate(DateTime(2026, 12, 6));
      expect(state().promisedError, isNull);
      wizard().next();
      expect(state().step, 3);
    });

    test('the promised date shortcuts count from the order date', () async {
      await open();
      wizard().setOrderDate(DateTime(2026, 12, 30));
      wizard().promiseInDays(3);
      expect(state().promisedDate, DateTime(2027, 1, 2));
      expect(state().promisedDate, state().promiseDate(3));
    });

    test('the order id must be above zero, or blank', () async {
      await open();
      goTo(2);
      wizard().setOrderNumber('0');
      wizard().next();
      expect(state().step, 2);
      expect(state().numberError, 'Enter a number above zero');
      wizard().setOrderNumber('');
      expect(state().numberError, isNull);
      wizard().next();
      expect(state().step, 3);
      expect(state().numberValue, isNull);
      expect(state().summary.orderNumber, 7);
    });

    test('the prescription step can be skipped', () async {
      await open();
      goTo(3);
      wizard().next();
      expect(state().step, 4);
      expect(state().prescription.isEmpty, isTrue);
    });

    test('the total must be above zero', () async {
      await open();
      goTo(4);
      wizard().next();
      expect(state().step, 4);
      expect(state().totalError, 'Enter an amount above zero');
      wizard().setTotal('0');
      wizard().next();
      expect(state().totalError, 'Enter an amount above zero');
      wizard().setTotal('abc');
      wizard().next();
      expect(state().step, 4);
    });

    test('a first payment cannot exceed the total, and is optional', () async {
      await open();
      goTo(4);
      wizard().setTotal('5000');
      wizard().setPayment('9000');
      wizard().next();
      expect(state().step, 4);
      expect(state().paymentError, 'Cannot exceed the total');
      expect(state().totalError, isNull);
      wizard().setPayment('2000');
      expect(state().paymentError, isNull);
      wizard().next();
      expect(state().step, 5);
      expect(state().isLast, isTrue);

      wizard().back();
      wizard().setPayment('');
      wizard().next();
      expect(state().step, 5);
    });

    test('a payment of zero or junk is refused', () async {
      await open();
      goTo(4);
      wizard().setTotal('5000');
      wizard().setPayment('0');
      wizard().next();
      expect(state().paymentError, 'Enter an amount above zero');
    });

    test('back goes a step and clears the step error', () async {
      await open();
      wizard().back();
      expect(state().step, 0);
      wizard().next();
      expect(state().stepError, isNotNull);
      wizard().selectCustomer(_ravi);
      wizard().next();
      wizard().back();
      expect(state().step, 0);
      expect(state().stepError, isNull);
    });

    test('next does nothing past the review', () async {
      await open();
      goTo(5);
      wizard().next();
      expect(state().step, 5);
    });
  });

  group('amounts', () {
    test('the share buttons fill the first payment from the total', () async {
      await open();
      wizard().payPercent(50);
      expect(state().payment, '');
      wizard().setTotal('5000');
      wizard().payPercent(50);
      expect(state().payment, '2500');
      expect(state().paymentPaise, 250000);
      wizard().payPercent(100);
      expect(state().paymentPaise, 500000);
    });

    test('the summary clamps what is paid and ignores a bad total', () async {
      await open();
      wizard().setPayment('300');
      expect(state().summary.total, 0);
      expect(state().summary.paid, 0);
      wizard().setTotal('200');
      expect(state().summary.total, 20000);
      expect(state().summary.paid, 20000);
      expect(state().summary.balance, 0);
      wizard().setTotal('1000');
      expect(state().summary.balance, 70000);
    });
  });

  group('creating', () {
    test('creates the order, hands it back and drops the draft', () async {
      await open();
      wizard().selectCustomer(_ravi);
      wizard().selectConsultant(_asha);
      wizard().setOrderNumber('10023');
      wizard().setTotal('5000');
      wizard().setPayment('2000');
      wizard().setMethod(PaymentMethod.upi);
      wizard().setPromisedDate(DateTime(2026, 12, 13));
      expect(drafts.read(), isNotNull);

      final order = await wizard().create();

      expect(order?.id, 'o1');
      expect(orders.created, {
        'number': 10023,
        'customerId': 'c1',
        'consultantId': 'k1',
        'orderDate': _today,
        'promisedDate': DateTime(2026, 12, 13),
        'status': OrderStatus.ordered,
        'total': 500000,
        'payment': 200000,
        'method': PaymentMethod.upi,
        'receivedBy': 'u1',
      });
      expect(orders.createdPrescription, isNull);
      expect(drafts.read(), isNull);
      expect(state().saving, isTrue);
    });

    test('a blank order id and payment are sent as null', () async {
      await open();
      wizard().selectCustomer(_ravi);
      wizard().setOrderNumber('');
      wizard().setTotal('100');
      await wizard().create();
      expect(orders.created?['number'], isNull);
      expect(orders.created?['payment'], isNull);
    });

    test(
      'a prescription with something in it is saved with the order',
      () async {
        await open();
        wizard().selectCustomer(_ravi);
        wizard().setTotal('100');
        wizard().setPrescription(_rx);
        await wizard().create();
        expect(orders.createdPrescription?.right.sph, 125);
      },
    );

    test(
      'a rule the repository refuses shows inline and keeps the draft',
      () async {
        await open();
        wizard().selectCustomer(_ravi);
        wizard().setOrderNumber('3');
        wizard().setTotal('100');
        orders.failWith = const DomainException('Order number 3 is taken');

        final order = await wizard().create();

        expect(order, isNull);
        expect(state().stepError, 'Order number 3 is taken');
        expect(state().saving, isFalse);
        expect(drafts.read()?.total, '100');

        // Fixing it and trying again works.
        orders.failWith = null;
        wizard().setOrderNumber('4');
        expect((await wizard().create())?.id, 'o1');
        expect(drafts.read(), isNull);
      },
    );

    test('an unexpected error is shown with a generic prefix', () async {
      await open();
      wizard().selectCustomer(_ravi);
      wizard().setTotal('100');
      orders.failWith = StateError('boom');
      await wizard().create();
      expect(state().stepError, startsWith('Something went wrong'));
    });

    test('nothing is created without a customer or a total', () async {
      await open();
      expect(await wizard().create(), isNull);
      expect(state().stepError, 'Pick or add a customer to continue');
      wizard().selectCustomer(_ravi);
      expect(await wizard().create(), isNull);
      expect(state().stepError, isNotNull);
      expect(orders.created, isNull);
    });
  });
}

class _NoNumberOrders extends Fake implements OrderRepository {
  @override
  Future<int> nextNumber() async => throw StateError('no database');
}

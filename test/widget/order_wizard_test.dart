import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/auth/auth.dart';
import 'package:optical/features/consultants/consultants.dart';
import 'package:optical/features/customers/customers.dart';
import 'package:optical/features/orders/orders.dart';

import '../support/memory_draft_store.dart';

const _user = AppUser(
  id: 'u1',
  username: 'staff',
  displayName: 'Staff',
  role: UserRole.staff,
  isActive: true,
);

class _FakeAuth extends AuthController {
  @override
  Future<AuthState> build() async => const AuthState.loggedIn(_user);
}

class _FakeCustomers extends Fake implements CustomerRepository {
  final all = const [
    Customer(
      id: 'c1',
      salutation: Salutation.mr,
      fullName: 'Ravi Kumar',
      phone1: '9876543210',
      ageGroup: AgeGroup.adult,
    ),
  ];

  @override
  Stream<List<Customer>> watchAll({String query = ''}) => Stream.value(all);

  @override
  Future<Customer?> getById(String id) async =>
      all.where((c) => c.id == id).firstOrNull;

  @override
  Stream<Customer?> watchById(String id) =>
      Stream.value(all.where((c) => c.id == id).firstOrNull);
}

class _FakeConsultants extends Fake implements ConsultantRepository {
  @override
  Stream<List<Consultant>> watchAll({String query = ''}) =>
      Stream.value(const []);

  @override
  Future<Consultant?> getById(String id) async => null;

  @override
  Stream<Consultant?> watchById(String id) => Stream.value(null);
}

class _FakeOrders extends Fake implements OrderRepository {
  Map<String, Object?>? created;

  int? createdNumber;
  Prescription? createdPrescription;

  @override
  Future<int> nextNumber() async => 1;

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
    createdNumber = number;
    createdPrescription = prescription;
    created = {
      'customerId': customerId,
      'consultantId': consultantId,
      'status': status,
      'total': totalAmount,
      'payment': firstPayment?.amount,
      'method': firstPayment?.method,
      'receivedBy': receivedBy,
    };
    return Order(
      id: 'new-order',
      number: 1,
      customerId: customerId,
      orderDate: orderDate,
      status: status,
      totalAmount: totalAmount,
    );
  }
}

Future<void> _openWizard(
  WidgetTester tester, {
  required _FakeOrders orders,
  required MemoryDraftStore drafts,
}) async {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const OrderWizardPage()),
      GoRoute(
        path: '/orders/:id',
        builder: (_, s) =>
            Scaffold(body: Text('detail ${s.pathParameters['id']}')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      // A fresh scope each time, as when the page is opened again.
      key: UniqueKey(),
      overrides: [
        authControllerProvider.overrideWith(_FakeAuth.new),
        customerRepositoryProvider.overrideWithValue(_FakeCustomers()),
        consultantRepositoryProvider.overrideWithValue(_FakeConsultants()),
        orderRepositoryProvider.overrideWithValue(orders),
        orderDraftStoreProvider.overrideWithValue(drafts),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  // In the real app the router keeps the session provider alive.
  final container = ProviderScope.containerOf(
    tester.element(find.byType(OrderWizardPage)),
  );
  await tester.runAsync(() => container.read(authControllerProvider.future));
}

void main() {
  prescriptionWizardTests();
  keyboardPickerTests();
  testWidgets(
    'wizard happy path: customer, skip consultant, total + payment, create',
    (tester) async {
      final orders = _FakeOrders();
      final drafts = MemoryDraftStore();
      await _openWizard(tester, orders: orders, drafts: drafts);

      // Step 1: cannot continue without a customer.
      expect(find.text('Who is it for?'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Who is it for?'), findsOneWidget);
      expect(find.text('Pick or add a customer to continue'), findsOneWidget);

      await tester.tap(find.text('Mr Ravi Kumar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      // Step 2: consultant is optional.
      expect(find.text('Which consultant?'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Step 3: defaults are fine.
      expect(find.text('Dates and status'), findsOneWidget);
      // The order id starts at the next number; the shop can change it.
      expect(find.byType(TextField), findsOneWidget);
      await tester.enterText(find.byType(TextField), '10023');
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Step 4: the prescription is optional too.
      expect(find.text('Prescription'), findsWidgets);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Step 5: a payment above the total is rejected, then fixed.
      expect(find.text('Total and payment'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Total amount'),
        '5000',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Amount received'),
        '9000',
      );
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Cannot exceed the total'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Amount received'),
        '2000',
      );
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Step 6: review shows the maths, then create.
      expect(find.text('Review'), findsOneWidget);
      expect(find.text('₹5,000'), findsOneWidget);
      expect(find.text('₹3,000'), findsOneWidget); // balance
      await tester.tap(find.text('Create order'));
      await tester.pumpAndSettle();

      expect(orders.created, {
        'customerId': 'c1',
        'consultantId': null,
        'status': OrderStatus.ordered,
        'total': 500000,
        'payment': 200000,
        'method': PaymentMethod.cash,
        'receivedBy': 'u1',
      });
      expect(orders.createdNumber, 10023);
      expect(orders.createdPrescription, isNull);
      expect(find.text('detail new-order'), findsOneWidget);
      // The order exists, so the draft is gone.
      expect(drafts.read(), isNull);
    },
  );

  testWidgets('every change is saved as a draft and comes back', (
    tester,
  ) async {
    final orders = _FakeOrders();
    final drafts = MemoryDraftStore();
    await _openWizard(tester, orders: orders, drafts: drafts);

    // Nothing entered yet: nothing saved, no discard button.
    expect(drafts.read(), isNull);
    expect(find.text('Discard draft'), findsNothing);

    await tester.tap(find.text('Mr Ravi Kumar'));
    await tester.pumpAndSettle();
    expect(drafts.read()?.customerId, 'c1');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Total amount'),
      '4200',
    );
    await tester.pumpAndSettle();
    expect(drafts.read()?.step, 4);
    expect(drafts.read()?.total, '4200');

    // Leave and come back: same step, same values, and a note about it.
    await tester.pumpWidget(const SizedBox());
    await _openWizard(tester, orders: orders, drafts: drafts);
    expect(find.text('Total and payment'), findsOneWidget);
    expect(find.text('Continuing from your saved draft.'), findsOneWidget);
    final total = tester.widget<TextFormField>(
      find.widgetWithText(TextFormField, 'Total amount'),
    );
    expect(total.controller?.text, '4200');

    // Discarding clears it and goes back to the start.
    await tester.tap(find.text('Discard draft'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(drafts.read(), isNull);
    expect(find.text('Who is it for?'), findsOneWidget);
  });
}

Future<void> _pickPower(
  WidgetTester tester,
  String cell, {
  required String sign,
  required String whole,
  required String fraction,
}) async {
  await tester.ensureVisible(find.byKey(ValueKey(cell)));
  await tester.tap(find.byKey(ValueKey(cell)));
  await tester.pumpAndSettle();
  final sheet = find.byKey(const ValueKey('wheel-picker'));
  for (final label in [sign, whole, fraction]) {
    await tester.tap(
      find.descendant(of: sheet, matching: find.text(label)).first,
    );
    await tester.pumpAndSettle();
  }
  await tester.tap(find.text('Done'));
  await tester.pumpAndSettle();
}

void prescriptionWizardTests() {
  testWidgets('a prescription filled in the wizard is saved with the order', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final orders = _FakeOrders();
    final drafts = MemoryDraftStore();
    await _openWizard(tester, orders: orders, drafts: drafts);

    await tester.tap(find.text('Mr Ravi Kumar'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    expect(
      find.text('Optional. Skip it if there is no eye test to record.'),
      findsOneWidget,
    );

    await _pickPower(
      tester,
      'right-sph',
      sign: '+',
      whole: '1',
      fraction: '.25',
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('right-sph')),
        matching: find.text('+1.25'),
      ),
      findsOneWidget,
    );
    // It is part of the draft straight away.
    expect(drafts.read()?.prescription?.right.sph, 125);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Total amount'),
      '5000',
    );
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Added'), findsWidgets);
    await tester.tap(find.text('Create order'));
    await tester.pumpAndSettle();

    expect(orders.createdPrescription?.right.sph, 125);
    expect(orders.createdPrescription?.left.isEmpty, isTrue);
  });

  testWidgets('the near row follows distance + ADD, and clearing works', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final drafts = MemoryDraftStore();
    await _openWizard(tester, orders: _FakeOrders(), drafts: drafts);
    await tester.tap(find.text('Mr Ravi Kumar'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }

    await _pickPower(
      tester,
      'right-sph',
      sign: '-',
      whole: '1',
      fraction: '.25',
    );
    // ADD has no sign wheel.
    await tester.ensureVisible(find.byKey(const ValueKey('right-addition')));
    await tester.tap(find.byKey(const ValueKey('right-addition')));
    await tester.pumpAndSettle();
    final sheet = find.byKey(const ValueKey('wheel-picker'));
    await tester.tap(
      find.descendant(of: sheet, matching: find.text('1')).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('+1.00'), findsOneWidget);
    // -1.25 + 1.00
    expect(find.text('-0.25'), findsOneWidget);

    // Clear empties the cell again.
    await tester.tap(find.byKey(const ValueKey('right-addition')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('wheel-picker')),
        matching: find.text('Clear'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('right-addition')),
        matching: find.text('–'),
      ),
      findsOneWidget,
    );
    expect(find.text('-0.25'), findsNothing);
  });

  testWidgets('"Same for both eyes" makes the left eye follow the right', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final drafts = MemoryDraftStore();
    await _openWizard(tester, orders: _FakeOrders(), drafts: drafts);
    await tester.tap(find.text('Mr Ravi Kumar'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }

    Finder cell(String key, String text) => find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.text(text),
    );

    await _pickPower(
      tester,
      'right-sph',
      sign: '+',
      whole: '1',
      fraction: '.25',
    );
    expect(cell('left-sph', '+1.25'), findsNothing);

    // Switching on copies what is there...
    await tester.tap(find.byKey(const ValueKey('same-eyes')));
    await tester.pumpAndSettle();
    expect(cell('left-sph', '+1.25'), findsOneWidget);
    expect(drafts.read()?.prescription?.left.sph, 125);

    // ...and later changes to the right follow.
    await _pickPower(
      tester,
      'right-sph',
      sign: '-',
      whole: '1',
      fraction: '.25',
    );
    expect(cell('left-sph', '-1.25'), findsOneWidget);

    // The left cells cannot be opened while tied.
    await tester.tap(find.byKey(const ValueKey('left-sph')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('wheel-picker')), findsNothing);

    // Off again: the left eye keeps its values and can be edited.
    await tester.tap(find.byKey(const ValueKey('same-eyes')));
    await tester.pumpAndSettle();
    await _pickPower(
      tester,
      'left-sph',
      sign: '+',
      whole: '1',
      fraction: '.25',
    );
    expect(cell('left-sph', '+1.25'), findsOneWidget);
    expect(cell('right-sph', '-1.25'), findsOneWidget);
  });
}

void keyboardPickerTests() {
  testWidgets('the arrow keys drive a picker on a wide window', (tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _openWizard(
      tester,
      orders: _FakeOrders(),
      drafts: MemoryDraftStore(),
    );
    await tester.tap(find.text('Mr Ravi Kumar'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const ValueKey('right-sph')));
    await tester.pumpAndSettle();
    // A dialog in the middle, not a sheet along the bottom.
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);

    Future<void> press(LogicalKeyboardKey key, [int times = 1]) async {
      for (var i = 0; i < times; i++) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }
    }

    // Sign wheel first: Down is '+'. Then right to the whole number, down
    // twice; right to the fraction, down once. +2.25.
    await press(LogicalKeyboardKey.arrowDown);
    await press(LogicalKeyboardKey.arrowRight);
    await press(LogicalKeyboardKey.arrowDown, 2);
    await press(LogicalKeyboardKey.arrowRight);
    await press(LogicalKeyboardKey.arrowDown);
    expect(find.text('+0.25'), findsNothing);
    await press(LogicalKeyboardKey.enter);

    expect(find.byType(Dialog), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('right-sph')),
        matching: find.text('+2.25'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Clear wipes one whole eye, and both when they are tied', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final drafts = MemoryDraftStore();
    await _openWizard(tester, orders: _FakeOrders(), drafts: drafts);
    await tester.tap(find.text('Mr Ravi Kumar'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }

    // Nothing to clear yet.
    expect(find.byKey(const ValueKey('right-clear')), findsNothing);

    await _pickPower(
      tester,
      'right-sph',
      sign: '+',
      whole: '1',
      fraction: '.25',
    );
    await _pickPower(
      tester,
      'left-sph',
      sign: '-',
      whole: '1',
      fraction: '.25',
    );
    expect(drafts.read()?.prescription?.right.sph, 125);
    expect(drafts.read()?.prescription?.left.sph, -125);

    await tester.tap(find.byKey(const ValueKey('right-clear')));
    await tester.pumpAndSettle();
    expect(drafts.read()?.prescription?.right.isEmpty, isTrue);
    expect(drafts.read()?.prescription?.left.sph, -125); // other eye kept
    expect(find.byKey(const ValueKey('right-clear')), findsNothing);

    // Tied together, clearing the right clears the left; the left card has
    // no button of its own.
    await _pickPower(
      tester,
      'right-sph',
      sign: '+',
      whole: '1',
      fraction: '.25',
    );
    await tester.tap(find.byKey(const ValueKey('same-eyes')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('left-clear')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('right-clear')));
    await tester.pumpAndSettle();
    expect(drafts.read()?.prescription?.isEmpty, isTrue);
    expect(drafts.read()?.prescription?.left.isEmpty, isTrue);
  });
}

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
}

class _FakeConsultants extends Fake implements ConsultantRepository {
  @override
  Stream<List<Consultant>> watchAll({String query = ''}) =>
      Stream.value(const []);

  @override
  Future<Consultant?> getById(String id) async => null;
}

class _FakeOrders extends Fake implements OrderRepository {
  Map<String, Object?>? created;

  int? createdNumber;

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
    required String receivedBy,
  }) async {
    createdNumber = number;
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

      // Step 4: a payment above the total is rejected, then fixed.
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

      // Step 5: review shows the maths, then create.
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
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Total amount'),
      '4200',
    );
    await tester.pumpAndSettle();
    expect(drafts.read()?.step, 3);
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

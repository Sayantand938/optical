import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/auth/auth.dart';
import 'package:optical/features/consultants/consultants.dart';
import 'package:optical/features/customers/customers.dart';
import 'package:optical/features/orders/orders.dart';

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
}

class _FakeConsultants extends Fake implements ConsultantRepository {
  @override
  Stream<List<Consultant>> watchAll({String query = ''}) =>
      Stream.value(const []);
}

class _FakeOrders extends Fake implements OrderRepository {
  Map<String, Object?>? created;

  @override
  Future<Order> create({
    required String customerId,
    String? consultantId,
    required DateTime orderDate,
    DateTime? promisedDate,
    required OrderStatus status,
    required int totalAmount,
    PaymentDraft? firstPayment,
    required String receivedBy,
  }) async {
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

void main() {
  testWidgets(
    'wizard happy path: customer, skip consultant, total + payment, create',
    (tester) async {
      final orders = _FakeOrders();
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
          overrides: [
            authControllerProvider.overrideWith(_FakeAuth.new),
            customerRepositoryProvider.overrideWithValue(_FakeCustomers()),
            consultantRepositoryProvider.overrideWithValue(_FakeConsultants()),
            orderRepositoryProvider.overrideWithValue(orders),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
      // In the real app the router keeps the session provider alive.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(OrderWizardPage)),
      );
      await tester.runAsync(
        () => container.read(authControllerProvider.future),
      );

      // Step 1: cannot continue without a customer.
      expect(find.text('Step 1 of 5 · Customer'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Step 1 of 5 · Customer'), findsOneWidget);

      await tester.tap(find.text('Mr Ravi Kumar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      // Step 2: consultant is optional.
      expect(find.text('Step 2 of 5 · Consultant'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Step 3: defaults are fine.
      expect(find.text('Step 3 of 5 · Dates and status'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Step 4: a payment above the total is rejected, then fixed.
      expect(find.text('Step 4 of 5 · Total and payment'), findsOneWidget);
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
      expect(find.text('Step 5 of 5 · Review'), findsOneWidget);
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
      expect(find.text('detail new-order'), findsOneWidget);
    },
  );
}

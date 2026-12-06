import 'dart:io';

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
import 'package:optical/features/profiles/profiles.dart';

import '../support/memory_draft_store.dart';

/// Renders the list and detail pages at phone, tablet and desktop widths with
/// a real font, so a layout that overflows fails here rather than on screen.

const _owner = AppUser(
  id: 'u1',
  username: 'owner',
  displayName: 'Asha Owner',
  role: UserRole.owner,
  isActive: true,
);

class _FakeAuth extends AuthController {
  @override
  Future<AuthState> build() async => const AuthState.loggedIn(_owner);
}

const _ravi = Customer(
  id: 'c1',
  salutation: Salutation.mr,
  fullName: 'Ravi Kumar Venkataraman Subramaniam',
  phone1: '9876543210',
  ageGroup: AgeGroup.adult,
);

class _Customers extends Fake implements CustomerRepository {
  @override
  Stream<List<Customer>> watchAll({String query = ''}) =>
      Stream.value(const [_ravi]);
  @override
  Stream<Map<String, int>> watchOrderCounts() => Stream.value({'c1': 3});
  @override
  Future<Customer?> getById(String id) async => _ravi;
  @override
  Stream<Customer?> watchById(String id) => Stream.value(_ravi);
}

const _meera = Consultant(
  id: 'k1',
  salutation: Salutation.dr,
  fullName: 'Meera Iyer',
  phone1: '9000000000',
  role: ConsultantRole.optometrist,
);

class _Consultants extends Fake implements ConsultantRepository {
  @override
  Stream<List<Consultant>> watchAll({String query = ''}) =>
      Stream.value(const [_meera]);
  @override
  Stream<Map<String, int>> watchOrderCounts() => Stream.value({'k1': 2});
  @override
  Future<Consultant?> getById(String id) async => _meera;
  @override
  Stream<Consultant?> watchById(String id) => Stream.value(_meera);
}

class _Users extends Fake implements UserRepository {
  @override
  Future<AppUser?> getById(String id) async => _owner;
}

Order _order(int n, OrderStatus s, {DateTime? due, DateTime? delivered}) =>
    Order(
      id: 'o$n',
      number: n,
      customerId: 'c1',
      consultantId: 'k1',
      orderDate: DateTime(2026, 11, 20),
      promisedDate: due,
      status: s,
      deliveredAt: delivered,
      totalAmount: 1234500,
    );

final _now = DateTime.now();

class _Orders extends Fake implements OrderRepository {
  @override
  Future<int> nextNumber() async => 6;

  final items = [
    OrderListItem(
      order: _order(
        1,
        OrderStatus.ordered,
        due: _now.subtract(const Duration(days: 4)),
      ),
      customerName: 'Mr ${_ravi.fullName}',
      customerPhone: _ravi.phone1,
      paid: 500000,
      consultantName: 'Dr Meera Iyer',
    ),
    OrderListItem(
      order: _order(
        2,
        OrderStatus.inLab,
        due: _now.add(const Duration(days: 6)),
      ),
      customerName: 'Mrs Short Name',
      customerPhone: '9123456780',
      paid: 0,
    ),
    OrderListItem(
      order: _order(3, OrderStatus.ready),
      customerName: 'Ms Ready One',
      customerPhone: '9123456781',
      paid: 1234500,
    ),
    OrderListItem(
      order: _order(
        4,
        OrderStatus.delivered,
        delivered: DateTime(2026, 11, 29),
      ),
      customerName: 'Mr Done',
      customerPhone: '9123456782',
      paid: 1234500,
    ),
    OrderListItem(
      order: _order(5, OrderStatus.cancelled),
      customerName: 'Mr Gone',
      customerPhone: '9123456783',
      paid: 200000,
    ),
  ];

  late final details = {
    for (final i in items)
      i.order.id: OrderDetail(
        order: i.order,
        payments: [
          if (i.paid > 0)
            Payment(
              id: 'p${i.order.number}',
              orderId: i.order.id,
              amount: i.paid,
              paidAt: DateTime(2026, 11, 21),
              method: PaymentMethod.upi,
              receivedBy: 'u1',
            ),
        ],
      ),
  };

  @override
  Stream<List<OrderListItem>> watchList(OrderFilter filter) =>
      Stream.value(items);

  @override
  Stream<OrderDetail?> watchDetail(String orderId) =>
      Stream.value(details[orderId]);
}

/// Order o1 has a full prescription (every row and long text); the rest none.
final _fullRx = Prescription(
  date: DateTime(2026, 11, 20),
  right: const EyePrescription(
    sph: -1225,
    cyl: -575,
    axis: 180,
    va: '6/60',
    nearVa: 'N36',
    addition: 350,
    clSph: -1225,
    clCyl: -575,
    clAxis: 180,
    clVa: '6/60',
  ),
  left: const EyePrescription(sph: 125, cyl: -50, axis: 90, va: '6/6'),
  pdRight: 315,
  pdLeft: 320,
  medicine:
      'Lubricant eye drops, 1 drop 4 times a day for two weeks, then review '
      'with the optometrist before continuing any longer',
  notes: 'Prefers a lighter frame; sensitive to glare when driving at night.',
);

class _Prescriptions extends Fake implements PrescriptionRepository {
  @override
  Stream<Prescription?> watchForOrder(String orderId) =>
      Stream.value(orderId == 'o1' ? _fullRx : null);

  @override
  Future<Prescription?> getForOrder(String orderId) async =>
      orderId == 'o1' ? _fullRx : null;
}

const _sizes = {
  'phone': Size(390, 844),
  'tablet': Size(760, 900),
  'laptop': Size(1100, 800),
  'desktop': Size(1440, 900),
};

void main() {
  setUpAll(() async {
    final inter = FontLoader('Inter');
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      final bytes = File('assets/fonts/Inter-$w.ttf').readAsBytesSync();
      inter.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await inter.load();
  });

  Future<void> show(
    WidgetTester tester,
    Size size,
    Widget page, {
    Brightness brightness = Brightness.light,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => page)],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(_FakeAuth.new),
          currentUserProvider.overrideWithValue(_owner),
          customerRepositoryProvider.overrideWithValue(_Customers()),
          consultantRepositoryProvider.overrideWithValue(_Consultants()),
          userRepositoryProvider.overrideWithValue(_Users()),
          orderRepositoryProvider.overrideWithValue(_Orders()),
          prescriptionRepositoryProvider.overrideWithValue(_Prescriptions()),
          orderDraftStoreProvider.overrideWithValue(MemoryDraftStore()),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: buildTheme(brightness),
          // Skip entrance animations so one pump shows the final layout.
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
  }

  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    for (final brightness in Brightness.values) {
      final tag = '$name ${brightness.name}';
      // Page area is the window minus the sidebar; see `isWideLayout`.
      final wide = name == 'laptop' || name == 'desktop';

      testWidgets('orders list, $tag', (tester) async {
        await show(tester, size, const OrdersPage(), brightness: brightness);
        expect(tester.takeException(), isNull);
        expect(find.textContaining('ORD-0001'), findsWidgets);
        // The table header only exists in the desktop layout.
        expect(find.text('PROMISED'), wide ? findsOneWidget : findsNothing);
      });

      testWidgets('customers list, $tag', (tester) async {
        await show(tester, size, const CustomersPage(), brightness: brightness);
        expect(tester.takeException(), isNull);
        expect(find.textContaining('Ravi Kumar'), findsWidgets);
        expect(find.text('AGE GROUP'), wide ? findsOneWidget : findsNothing);
      });

      testWidgets('consultants list, $tag', (tester) async {
        await show(
          tester,
          size,
          const ConsultantsPage(),
          brightness: brightness,
        );
        expect(tester.takeException(), isNull);
        expect(find.textContaining('Meera Iyer'), findsWidgets);
        expect(find.text('ROLE'), wide ? findsOneWidget : findsNothing);
      });

      testWidgets('customer profile, $tag', (tester) async {
        await show(
          tester,
          size,
          const CustomerProfilePage(customerId: 'c1'),
          brightness: brightness,
        );
        expect(tester.takeException(), isNull);
        expect(find.textContaining('Ravi Kumar'), findsWidgets);
        expect(find.text('Order history'), findsOneWidget);
        expect(find.text('ORD-0001'), findsOneWidget);
        expect(find.text('Total billed'), findsOneWidget);
        // Phone and gender are always on the identity tile.
        expect(find.text('Phone'), findsOneWidget);
        expect(find.text('Gender'), findsOneWidget);
        expect(find.text('Not set'), findsWidgets);
        // Edit and Delete sit under the kebab menu.
        await tester.tap(find.byTooltip('More'));
        await tester.pumpAndSettle();
        expect(find.text('Edit'), findsOneWidget);
        expect(find.text('Delete'), findsOneWidget);
      });

      testWidgets('consultant profile, $tag', (tester) async {
        await show(
          tester,
          size,
          const ConsultantProfilePage(consultantId: 'k1'),
          brightness: brightness,
        );
        expect(tester.takeException(), isNull);
        expect(find.textContaining('Meera Iyer'), findsWidgets);
        expect(find.text('Order history'), findsOneWidget);
        expect(find.text('Customers'), findsOneWidget);
        expect(find.text('Phone'), findsOneWidget);
        expect(find.text('Gender'), findsOneWidget);
      });

      testWidgets('order wizard, every step, $tag', (tester) async {
        await show(
          tester,
          size,
          const OrderWizardPage(),
          brightness: brightness,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Who is it for?'), findsOneWidget);
        Future<void> next(String title) async {
          await tester.tap(find.text('Next'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          // The summary beside the steps (wide) has a row of the same name.
          expect(
            find.text(title),
            title == 'Prescription' ? findsWidgets : findsOneWidget,
          );
        }

        await tester.tap(find.textContaining('Ravi Kumar').first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await next('Which consultant?');
        await next('Dates and status');
        await next('Prescription');
        // The whole form is on screen without overflowing.
        expect(find.text('Right eye'), findsOneWidget);
        await next('Total and payment');
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Total amount'),
          '12345',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Amount received'),
          '5000',
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await next('Review');
        expect(find.text('Create order'), findsOneWidget);
      });

      testWidgets('prescription form, $tag', (tester) async {
        await show(
          tester,
          size,
          const PrescriptionPage(orderId: 'o1'),
          brightness: brightness,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Right eye'), findsOneWidget);
        expect(find.text('-12.25'), findsWidgets);
        expect(find.text('Remove'), findsOneWidget);
        // Scroll to the bottom: PD, medicine and notes lay out too.
        await tester.dragUntilVisible(
          find.text('Prescribe medicine'),
          find.byType(ListView).first,
          const Offset(0, -300),
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('new prescription form, $tag', (tester) async {
        await show(
          tester,
          size,
          const PrescriptionPage(orderId: 'o2'),
          brightness: brightness,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Remove'), findsNothing);
      });

      for (final id in ['o1', 'o2', 'o4', 'o5']) {
        testWidgets('order $id detail, $tag', (tester) async {
          await show(
            tester,
            size,
            OrderDetailPage(orderId: id),
            brightness: brightness,
          );
          expect(tester.takeException(), isNull);
          expect(find.textContaining('ORD-000${id[1]}'), findsWidgets);
          await tester.dragUntilVisible(
            find.text('Prescription'),
            find.byType(ListView).first,
            const Offset(0, -300),
          );
          expect(find.text('Prescription'), findsOneWidget);
          // Only o1 has one to show; a delivered or cancelled order has no
          // Add button for it (the owner may still edit a delivered one).
          expect(
            find.text('No prescription recorded'),
            id == 'o1' ? findsNothing : findsOneWidget,
          );
          if (id == 'o1') expect(find.text('Right eye'), findsOneWidget);
          // The invoice card is last: print, and save (desktop) or share.
          await tester.dragUntilVisible(
            find.text('Invoice'),
            find.byType(ListView).first,
            const Offset(0, -300),
          );
          expect(find.text('Print'), findsOneWidget);
          expect(find.text('Save PDF'), findsOneWidget);
          // Only an order with a prescription can include it.
          expect(
            find.byKey(const ValueKey('invoice-with-prescription')),
            id == 'o1' ? findsOneWidget : findsNothing,
          );
        });
      }
    }
  }
}

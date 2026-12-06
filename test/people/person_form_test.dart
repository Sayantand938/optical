import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:optical/core/core.dart';
import 'package:optical/features/customers/customers.dart';

class _Customers extends Fake implements CustomerRepository {
  final saved = <Customer>[];

  @override
  Future<List<Customer>> findDuplicates({
    required String fullName,
    required String phone,
    String? excludeId,
  }) async => const [];

  @override
  Future<void> save(Customer customer) async => saved.add(customer);
}

void main() {
  late _Customers repo;
  Customer? done;

  Future<void> pumpForm(WidgetTester tester, {Size? size}) async {
    tester.view.physicalSize = size ?? const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repo = _Customers();
    done = null;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [customerRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: Scaffold(body: CustomerForm(onSaved: (c) => done = c)),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('an empty form shows what is missing and saves nothing', (
    tester,
  ) async {
    await pumpForm(tester);
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Phone is required'), findsOneWidget);
    expect(find.text('Salutation is required'), findsOneWidget);
    expect(find.text('Age group is required'), findsOneWidget);
    expect(repo.saved, isEmpty);
    expect(done, isNull);
  });

  testWidgets('a filled form saves and calls onSaved', (tester) async {
    await pumpForm(tester);
    await tester.tap(find.text('Mrs'));
    await tester.enterText(find.byType(TextField).at(0), 'Asha Rao');
    await tester.enterText(find.byType(TextField).at(1), '98765x43210999');
    await tester.tap(find.text('Adult (20–39)'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump();
    expect(repo.saved, hasLength(1));
    final c = repo.saved.single;
    expect(c.fullName, 'Asha Rao');
    // Letters are refused and the number stops at ten digits.
    expect(c.phone1, '9876543210');
    expect(c.salutation, Salutation.mrs);
    expect(c.ageGroup, AgeGroup.adult);
    expect(c.gender, isNull);
    expect(done?.id, c.id);
  });

  testWidgets('the wide form shows a live preview of the name', (tester) async {
    await pumpForm(tester, size: const Size(1400, 900));
    expect(find.text('New customer'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'Asha Rao');
    await tester.pump();
    expect(find.text('Asha Rao'), findsWidgets);
    expect(find.text('New customer'), findsNothing);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:optical/core/core.dart';
import 'package:optical/core/ui/ui.dart';

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  testWidgets('a long table shows one page, then more on request', (
    tester,
  ) async {
    const total = Sizes.tablePageRows * 2 + 5;
    await tester.binding.setSurfaceSize(const Size(1200, 20000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _host(
        DataTableCard(
          cols: const [Col.flex(1)],
          headers: const ['Name'],
          rows: [
            for (var i = 0; i < total; i++)
              GridRow(cols: const [Col.flex(1)], cells: [Text('row $i')]),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(GridRow), findsNWidgets(Sizes.tablePageRows + 1));
    expect(find.text('row ${Sizes.tablePageRows}'), findsNothing);

    await tester.tap(find.textContaining('Show'));
    await tester.pumpAndSettle();
    expect(find.text('row ${Sizes.tablePageRows}'), findsOneWidget);

    await tester.tap(find.textContaining('Show'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Show'), findsNothing);
    expect(find.text('row ${total - 1}'), findsOneWidget);
  });

  testWidgets('a search box reports once typing pauses, with the last text', (
    tester,
  ) async {
    final seen = <String>[];
    await tester.pumpWidget(
      _host(InlineSearch(hint: 'Search', onChanged: seen.add)),
    );
    await tester.enterText(find.byType(TextField), 'r');
    await tester.pump(const Duration(milliseconds: 50));
    await tester.enterText(find.byType(TextField), 'ra');
    await tester.pump(const Duration(milliseconds: 50));
    await tester.enterText(find.byType(TextField), 'rav');
    expect(seen, isEmpty);
    await tester.pump(Timings.searchDebounce);
    expect(seen, ['rav']);
  });

  testWidgets('rows past the first screenful appear without an entrance delay', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const Column(
          children: [
            FadeSlideIn(index: 0, child: Text('first')),
            FadeSlideIn(index: 30, child: Text('late')),
          ],
        ),
      ),
    );
    // Before any time passes: the late row is fully visible, the first is not.
    double opacityOf(String text) => tester
        .widgetList<Opacity>(
          find.ancestor(of: find.text(text), matching: find.byType(Opacity)),
        )
        .fold(1.0, (a, o) => a * o.opacity);
    expect(opacityOf('late'), 1);
    expect(opacityOf('first'), lessThan(1));
    await tester.pumpAndSettle();
  });
}

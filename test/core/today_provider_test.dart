import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:optical/core/providers.dart';

void main() {
  testWidgets('todayProvider moves to the next day at local midnight', (
    tester,
  ) async {
    var now = DateTime(2026, 6, 10, 22, 30);
    final container = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    addTearDown(container.dispose);
    final seen = <DateTime>[];
    container.listen(todayProvider, (_, next) => seen.add(next));

    expect(container.read(todayProvider), DateTime(2026, 6, 10));

    now = DateTime(2026, 6, 11, 0, 0, 1);
    await tester.pump(const Duration(hours: 2));
    expect(container.read(todayProvider), DateTime(2026, 6, 11));
    expect(seen, [DateTime(2026, 6, 11)]);
  });
}

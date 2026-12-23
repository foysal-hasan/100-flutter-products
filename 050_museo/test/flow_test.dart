import 'package:museo/app.dart';
import 'package:museo/data/mock_seed.dart';

import 'support/test_app.dart';

void main() {
  Future<void> launch(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'museo',
      seed: mockSeed,
      app: (s) => MuseoApp(services: s),
    );
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('plays a work by its wall number', (tester) async {
    await launch(tester);
    await tester.open(find.text('Enter a wall number'));
    for (final digit in ['3', '0', '1']) {
      await tester.tap(find.byKey(ValueKey('key_$digit')));
    }
    await settle(tester);
    expect(find.text('Tide Cloth'), findsOneWidget);
    await tester.open(find.byTooltip('Listen'));
    expect(find.byTooltip('Pause guide'), findsOneWidget);
    expect(find.text('02:00'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('follows a tour to the end', (tester) async {
    await launch(tester);
    await tester.tab(3);
    await tester.open(find.text('Mirela Doss in three acts'));
    await tester.open(find.text('Start tour'));
    expect(find.text('Stop 1 of 3'), findsOneWidget);
    await tester.open(find.text('Next stop'));
    await tester.open(find.text('Next stop'));
    await tester.open(find.text('Finish tour'));
    expect(find.text('Tour complete'), findsOneWidget);
    await tester.open(find.text('Done'));
    await tester.tab(4);
    expect(find.textContaining('11 of 23 works seen'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('cancels a ticket for a refund', (tester) async {
    await launch(tester);
    await tester.open(find.text('Your next visit'));
    await tester.open(find.text('Cancel and refund'));
    await tester.open(find.widgetWithText(FilledButton, 'Cancel ticket'));
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Refunded'), findsOneWidget);
    await finish(tester);
  });
}

import 'package:plantora/app.dart';
import 'package:plantora/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'plantora',
    seed: mockSeed,
    app: (s) => PlantoraApp(services: s),
  );
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  smokeTest(
    name: 'plantora',
    seed: mockSeed,
    app: (s) => PlantoraApp(services: s),
  );

  testWidgets('orders a plant for a chosen day and cancels', (tester) async {
    await _launch(tester);
    await tester.tab(2);
    await tester.open(find.text('Snake Plant'));
    await tester.open(find.textContaining('Add to basket'));
    await tester.open(find.text('View'));
    await tester.open(find.text('Choose delivery day'));
    await tester.open(find.textContaining('Order for'));
    expect(find.textContaining('See you'), findsOneWidget);
    await tester.open(find.text('View order'));
    await tester.open(find.text('Cancel order'));
    await tester.tap(find.widgetWithText(FilledButton, 'Cancel order'));
    await settle(tester);
    expect(find.text('Cancelled'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('ticks off care and undoes it', (tester) async {
    await _launch(tester);
    expect(find.text('Water Slim'), findsNothing);
    final task = find.byTooltip('Watered Franny');
    expect(task, findsOneWidget);
    await tester.open(task);
    expect(task, findsNothing);
    await tester.open(find.text('Undo'));
    expect(task, findsOneWidget);
    await _finish(tester);
  });

  testWidgets('moves a delivered plant into the garden', (tester) async {
    await _launch(tester);
    await tester.open(find.byTooltip('Account').hitTestable());
    await tester.open(find.text('Orders'));
    await tester.open(find.textContaining('String of Hearts'));
    await tester.open(find.text('Add to garden'));
    await tester.enterText(find.byKey(const ValueKey('nickname')), 'Juliet');
    await tester.open(find.text('Add to garden'));
    expect(find.text('In your garden'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.pageBack();
      await settle(tester);
    }
    await tester.tab(1);
    expect(find.text('Juliet'), findsOneWidget);
    await _finish(tester);
  });
}

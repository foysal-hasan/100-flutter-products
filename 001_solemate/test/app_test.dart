import 'package:solemate/app.dart';
import 'package:solemate/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'solemate',
    seed: mockSeed,
    app: (s) => SolemateApp(services: s),
  );
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  smokeTest(
    name: 'solemate',
    seed: mockSeed,
    app: (s) => SolemateApp(services: s),
  );

  testWidgets('buys a pair, then cancels the order', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Search model, brand or colour'));
    await tester.enterText(find.byType(TextField), 'aero drift');
    await settle(tester);
    expect(find.text('1 pair'), findsOneWidget);
    await tester.open(find.text('Halden, Ember / Bone'));
    await tester.open(find.text('42'));
    await tester.open(find.text('Add EU 42 to cart'));
    await tester.open(find.text('View cart'));
    await tester.open(find.text('Checkout'));
    await tester.open(find.textContaining('Place order'));
    expect(find.text('Order placed'), findsOneWidget);
    await tester.open(find.text('Track order'));
    await tester.open(find.text('Cancel order'));
    await tester.tap(find.widgetWithText(FilledButton, 'Cancel order'));
    await settle(tester);
    expect(find.text('Cancelled'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('enters a draw, changes size and leaves', (tester) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.open(find.text('Aero Drift "Kiln"').hitTestable());
    await tester.open(find.text('Enter the draw'));
    await tester.open(find.text('43'));
    await tester.open(find.text('Enter for free'));
    expect(find.text('Your ticket, EU 43'), findsOneWidget);
    await tester.open(find.text('Change size'));
    await tester.open(find.text('42'));
    await tester.open(find.text('Save size'));
    expect(find.text('Your ticket, EU 42'), findsOneWidget);
    await tester.open(find.text('Leave draw'));
    await tester.open(find.text('Leave'));
    expect(find.text('Enter the draw'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('watches a sold-out size and removes it with undo', (
    tester,
  ) async {
    await _launch(tester);
    await tester.open(find.text('Search model, brand or colour'));
    await tester.enterText(find.byType(TextField), 'aero drift');
    await settle(tester);
    await tester.open(find.text('Halden, Ember / Bone'));
    await tester.open(find.text('45'));
    await tester.open(find.text('Tell me when it is back'));
    await tester.pageBack();
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    await tester.tab(3);
    await tester.open(find.text('Size alerts'));
    expect(find.text('Aero Drift, EU 45'), findsOneWidget);
    await tester.open(find.byTooltip('Remove alert'));
    expect(find.text('Aero Drift, EU 45'), findsNothing);
    await tester.open(find.text('Undo'));
    expect(find.text('Aero Drift, EU 45'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('size system applies across the shop', (tester) async {
    await _launch(tester);
    expect(find.text('In your size, EU 42'), findsOneWidget);
    await tester.tab(3);
    await tester.open(find.byTooltip('Settings'));
    await tester.open(find.text('US'));
    await tester.pageBack();
    await settle(tester);
    await tester.tab(0);
    expect(find.text('In your size, US 9'), findsOneWidget);
    await _finish(tester);
  });
}

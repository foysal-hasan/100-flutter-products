import 'package:stockroom/app.dart';
import 'package:stockroom/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _start(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390, 844) * 2
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'stockroom',
    seed: mockSeed,
    app: (s) => StockroomApp(services: s),
  );
}

Future<void> _stop(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  smokeTest(
    name: 'stockroom',
    seed: mockSeed,
    app: (s) => StockroomApp(services: s),
  );

  testWidgets('recording stock in updates the quantity on hand', (t) async {
    await _start(t);
    await t.tab(1);
    await t.open(find.text('Hex bolt M8 x 40'));
    expect(find.text('940 on hand'), findsOneWidget);
    await t.open(find.text('Stock in'));
    await t.enterText(find.byType(TextFormField).first, '10');
    await t.open(find.text('Record stock in'));
    expect(find.text('950 on hand'), findsOneWidget);
    await _stop(t);
  });

  testWidgets('stock out is limited to what the location holds', (t) async {
    await _start(t);
    await t.tab(1);
    await t.open(find.text('Hex bolt M8 x 40'));
    await t.open(find.text('Stock out'));
    await t.enterText(find.byType(TextFormField).first, '761');
    await t.open(find.text('Record stock out'));
    expect(find.text('Only 760 available here'), findsOneWidget);
    await _stop(t);
  });

  testWidgets('receiving a delivery completes the order', (t) async {
    await _start(t);
    await t.tab(2);
    await t.open(find.text('PO-1044'));
    expect(find.text('0 of 16 units received'), findsOneWidget);
    await t.open(find.text('Receive goods'));
    await t.open(find.text('Add 16 units to stock'));
    expect(find.text('16 of 16 units received'), findsOneWidget);
    expect(find.text('Received'), findsOneWidget);
    await _stop(t);
  });

  testWidgets('posting a count corrects stock and leaves an audit line', (
    t,
  ) async {
    await _start(t);
    await t.open(find.text('Count'));
    await t.open(find.textContaining('SC-1013'));
    await t.open(find.text('Post corrections'));
    await t.open(find.text('Post'));
    expect(find.text('Posted'), findsOneWidget);
    await t.pageBack();
    await settle(t);
    await t.pageBack();
    await settle(t);
    await t.open(find.byTooltip('Settings'));
    await t.open(find.text('Audit trail'));
    expect(find.text('Posted SC-1013 with 2 corrections'), findsOneWidget);
    await _stop(t);
  });
}

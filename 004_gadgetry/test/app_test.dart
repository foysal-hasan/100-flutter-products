import 'package:gadgetry/app.dart';
import 'package:gadgetry/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'gadgetry',
    seed: mockSeed,
    app: (s) => GadgetryApp(services: s),
  );
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

Future<void> _search(WidgetTester tester, String name) async {
  await tester.enterText(find.byType(TextField).hitTestable(), name);
  await settle(tester);
}

void main() {
  smokeTest(
    name: 'gadgetry',
    seed: mockSeed,
    app: (s) => GadgetryApp(services: s),
  );

  testWidgets('buys with cover, trade-in and monthly payments', (tester) async {
    await _launch(tester);
    await _search(tester, 'forge');
    await tester.open(find.text('Forge 16 Creator'));
    await tester.open(find.text('Add to cart'));
    await tester.open(find.text('View cart'));
    await tester.open(find.text('Shield plan'));
    await tester.open(find.text('Checkout'));
    await tester.open(find.text('Pixelon 8'));
    await tester.open(find.text('12 months'));
    // 2199 + 264 cover - 255 trade-in
    await tester.open(find.textContaining('Place order'));
    expect(find.text('Order placed'), findsOneWidget);
    expect(find.text(r'$2,208.00'), findsOneWidget);
    await tester.open(find.text('Track order'));
    await tester.open(find.text('Cancel order'));
    await tester.tap(find.widgetWithText(FilledButton, 'Cancel order'));
    await settle(tester);
    expect(find.textContaining('Nothing was'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('compares two laptops', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Laptops').hitTestable());
    await tester.open(find.byTooltip('Compare').first);
    await tester.tab(1);
    await tester.open(find.byIcon(Icons.add_rounded).hitTestable());
    expect(find.textContaining('suits you best'), findsOneWidget);
    await tester.open(find.text('Only show differences'));
    expect(find.text('Weight'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('claims a price match', (tester) async {
    await _launch(tester);
    await tester.tab(4);
    await tester.open(find.text('Orders'));
    await tester.open(find.textContaining('back to claim'));
    await tester.open(find.text('Claim'));
    expect(find.text('Claim'), findsNothing);
    expect(find.textContaining('price match'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('files a free repair and withdraws it', (tester) async {
    await _launch(tester);
    await tester.tab(2);
    await tester.open(find.text('AeroBook 14'));
    await tester.open(find.text('Report a fault'));
    await tester.open(find.text('Battery drains fast'));
    await tester.enterText(find.byType(TextFormField), 'Two hours at most.');
    await tester.open(find.text('Request free repair'));
    await tester.open(find.text('Withdraw repair'));
    await tester.open(find.text('Withdraw'));
    expect(find.textContaining('Withdrawn'), findsOneWidget);
    await _finish(tester);
  });
}

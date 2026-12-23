import 'package:posly/app.dart';
import 'package:posly/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _start(WidgetTester tester, {bool isTablet = false}) async {
  tester.view
    ..physicalSize =
        (isTablet ? const Size(1100, 800) : const Size(390, 844)) * 2
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'posly',
    seed: mockSeed,
    app: (s) => PoslyApp(services: s),
  );
}

Future<void> _stop(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  smokeTest(
    name: 'posly',
    seed: mockSeed,
    app: (s) => PoslyApp(services: s),
  );

  testWidgets('sells an item for cash and shows the change', (t) async {
    await _start(t);
    await t.open(find.text('Espresso'));
    await t.open(find.text('View ticket'));
    await t.open(find.textContaining('Charge'));
    await t.open(find.text(r'$10'));
    await t.open(find.text('Complete sale'));
    expect(find.text('Receipt'), findsOneWidget);
    expect(find.text(r'Give $6.98 change'), findsOneWidget);
    await t.open(find.text('New sale'));
    expect(find.text('Tap items to start a ticket'), findsOneWidget);
    await _stop(t);
  });

  testWidgets('selling reduces stock until the item is sold out', (t) async {
    await _start(t);
    await t.open(find.text('Halloumi wrap'));
    for (var i = 0; i < 2; i++) {
      await t.open(find.byTooltip('Increase'));
    }
    await t.open(find.textContaining('Add  '));
    await t.open(find.text('View ticket'));
    await t.open(find.textContaining('Charge'));
    await t.open(find.text('Card'));
    await t.open(find.text('Complete sale'));
    await t.open(find.text('New sale'));
    await t.enterText(find.byType(TextField).first, 'Halloumi');
    await settle(t);
    expect(find.text('Sold out'), findsOneWidget);
    await _stop(t);
  });

  testWidgets('cashiers cannot refund or give large discounts', (t) async {
    await _start(t);
    await t.open(find.byTooltip('Settings'));
    await t.open(find.text('Working as'));
    await t.open(find.text('Cashier'));
    await t.pageBack();
    await settle(t);
    await t.open(find.text('Espresso'));
    await t.open(find.text('View ticket'));
    expect(find.text('10%'), findsOneWidget);
    expect(find.text('20%'), findsNothing);
    await t.pageBack();
    await settle(t);
    await t.tab(1);
    await t.open(find.textContaining(' × ').hitTestable());
    expect(find.text('Only managers can refund.'), findsOneWidget);
    await _stop(t);
  });

  testWidgets('closing the drawer blocks sales until it is opened', (t) async {
    await _start(t);
    await t.tab(1);
    await t.open(find.byTooltip('Cash drawer'));
    await t.open(find.text('Close drawer'));
    await t.enterText(find.byKey(const ValueKey('count_10000')), '2');
    await settle(t);
    await t.open(find.text(r'Close with $200.00'));
    await t.open(find.widgetWithText(FilledButton, 'Close drawer').last);
    expect(find.text('The drawer is closed'), findsOneWidget);
    await t.pageBack();
    await settle(t);
    await t.tab(0);
    await t.open(find.text('Espresso'));
    await t.open(find.text('View ticket'));
    await t.open(find.textContaining('Charge'));
    expect(find.text('Open the cash drawer'), findsOneWidget);
    await _stop(t);
  });

  testWidgets('a parked ticket can be continued', (t) async {
    await _start(t);
    await t.open(find.byTooltip('Open tickets'));
    await t.open(find.text('Table 4'));
    await t.open(find.text('Table 4'));
    expect(find.text('Ticket'), findsOneWidget);
    await _stop(t);
  });

  testWidgets('tablets show the ticket beside the menu', (t) async {
    await _start(t, isTablet: true);
    expect(find.text('Tap items on the left.'), findsOneWidget);
    await t.open(find.text('Espresso'));
    expect(find.text(r'Charge $3.02'), findsOneWidget);
    expect(t.takeException(), isNull);
    await _stop(t);
  });
}

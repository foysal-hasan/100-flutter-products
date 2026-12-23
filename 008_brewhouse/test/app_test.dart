import 'package:brewhouse/app.dart';
import 'package:brewhouse/data/mock_seed.dart';
import 'package:brewhouse/domain/clock.dart';

import 'support/test_app.dart';

final _morning = DateTime(2026, 12, 16, 8, 40);

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390, 1200)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'brewhouse',
    seed: mockSeed,
    app: (s) => BrewhouseApp(services: s),
  );
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  Clock.now = () => _morning;
  setUp(() => Clock.now = () => _morning);

  smokeTest(
    name: 'brewhouse',
    seed: mockSeed,
    app: (s) => BrewhouseApp(services: s),
  );

  testWidgets('customises, orders with the card and cancels for a refund', (
    tester,
  ) async {
    await _launch(tester);
    await tester.tab(3);
    expect(find.text(r'$22.80'), findsOneWidget);

    await tester.tab(1);
    await tester.open(find.text('Flat White'));
    await tester.open(find.text('Large'));
    await tester.open(find.text(r'Add $4.70'));
    await tester.tab(2);
    await tester.open(find.textContaining('Choose pickup'));
    await tester.open(find.textContaining('Order  ·'));
    expect(find.text('Order received'), findsOneWidget);

    await tester.open(find.text('Cancel order'));
    await tester.open(find.widgetWithText(FilledButton, 'Cancel order'));
    expect(find.text('Cancelled'), findsOneWidget);
    await tester.open(find.byType(BackButton));
    await tester.tab(3);
    expect(find.text(r'$22.80'), findsOneWidget);
    expect(find.text(r'+$4.70'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('a gift code tops up the card once', (tester) async {
    await _launch(tester);
    await tester.tab(3);
    await tester.open(find.text('Gifts'));
    await tester.enterText(find.byType(TextField), 'plum-7k2m');
    await tester.open(find.text('Redeem'));
    await tester.enterText(find.byType(TextField), 'plum-7k2m');
    await tester.open(find.text('Redeem'));
    expect(find.text('This code was already used'), findsOneWidget);
    await tester.open(find.byType(BackButton));
    expect(find.text(r'$32.80'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('removing a drink from the bag can be undone', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Monday armour'));
    await tester.tab(2);
    await tester.open(find.byTooltip('Decrease'));
    expect(find.text('Nothing brewing yet'), findsOneWidget);
    await tester.open(find.text('Undo'));
    expect(find.text('Flat White'), findsOneWidget);
    await _close(tester);
  });
}

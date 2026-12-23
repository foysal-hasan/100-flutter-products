import 'package:forkful/app.dart';
import 'package:forkful/data/mock_seed.dart';
import 'package:forkful/domain/clock.dart';
import 'package:forkful/presentation/widgets/restaurant_card.dart';

import 'support/test_app.dart';

final _evening = DateTime(2026, 12, 16, 18, 40);

Future<void> _launch(WidgetTester tester) => pumpTestApp(
  tester,
  name: 'forkful',
  seed: mockSeed,
  app: (s) => ForkfulApp(services: s),
);

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  Clock.now = () => _evening;
  setUp(() => Clock.now = () => _evening);

  smokeTest(
    name: 'forkful',
    seed: mockSeed,
    app: (s) => ForkfulApp(services: s),
  );

  testWidgets('orders a dish, tracks it and cancels in time', (tester) async {
    await _launch(tester);
    await tester.open(find.widgetWithText(RestaurantCard, 'Olive Grove'));
    await tester.open(find.byTooltip('Add Falafel Plate'));
    await tester.open(find.textContaining('Add  \$'));
    await tester.open(find.text('View cart'));
    await tester.open(find.text('Go to checkout'));
    await tester.open(find.textContaining('Place order'));
    expect(find.text('Order confirmed'), findsOneWidget);

    await tester.open(find.text('Cancel order'));
    await tester.open(find.widgetWithText(FilledButton, 'Cancel order'));
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Order again'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('required options block adding a dish', (tester) async {
    await _launch(tester);
    await tester.open(find.widgetWithText(RestaurantCard, 'Ember & Bun'));
    await tester.open(find.byTooltip('Add Smoky Ember Burger'));
    final blocked = find.widgetWithText(FilledButton, 'Choose your bun');
    expect(tester.widget<FilledButton>(blocked).onPressed, isNull);
    await tester.open(find.text('Brioche'));
    expect(find.text('Add  \$13.50'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('deleting an address can be undone', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Account'));
    await tester.open(find.text('Addresses'));
    await tester.open(find.byTooltip('Options for Studio'));
    await tester.open(find.text('Delete'));
    expect(find.text('Studio'), findsNothing);
    await tester.open(find.text('Undo'));
    expect(find.text('Studio'), findsOneWidget);
    await _close(tester);
  });
}

import 'package:pantrypal/app.dart';
import 'package:pantrypal/data/mock_seed.dart';
import 'package:pantrypal/domain/clock.dart';

import 'support/test_app.dart';

final _morning = DateTime(2026, 12, 16, 9, 30);

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390, 1400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'pantrypal',
    seed: mockSeed,
    app: (s) => PantryPalApp(services: s),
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
    name: 'pantrypal',
    seed: mockSeed,
    app: (s) => PantryPalApp(services: s),
  );

  testWidgets('a shop moves from the list to the shelf', (tester) async {
    await _launch(tester);
    await tester.tab(2);
    await tester.open(find.text('Penne'));
    await tester.open(find.text('Put away 2 items'));
    await tester.open(find.textContaining('Done'));
    expect(find.text('Penne'), findsNothing);
    await tester.tab(1);
    await tester.open(find.text('Penne'));
    expect(find.textContaining('4 packs'), findsWidgets);
    expect(find.text('Bought 4 packs'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('using food can be undone', (tester) async {
    await _launch(tester);
    expect(find.text('Chicken thighs'), findsOneWidget);
    await tester.open(find.byTooltip('Use one Chicken thighs'));
    expect(find.text('Chicken thighs'), findsNothing);
    await tester.open(find.text('Undo'));
    expect(find.text('Chicken thighs'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('throwing food away is recorded with a reason', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Feta'));
    await tester.open(find.byTooltip('Options for this stock'));
    await tester.open(find.text('Throw away'));
    await tester.open(find.widgetWithText(FilledButton, 'Throw away'));
    expect(find.text('Thrown away 1 pack'), findsOneWidget);
    expect(find.textContaining('Alex, Today, Expired'), findsOneWidget);
    await _close(tester);
  });
}

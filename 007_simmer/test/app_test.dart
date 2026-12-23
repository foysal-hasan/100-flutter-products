import 'package:simmer/app.dart';
import 'package:simmer/data/mock_seed.dart';
import 'package:simmer/domain/clock.dart';

import 'support/test_app.dart';

final _evening = DateTime(2026, 12, 16, 18, 40);

Future<void> _launch(WidgetTester tester) => pumpTestApp(
  tester,
  name: 'simmer',
  seed: mockSeed,
  app: (s) => SimmerApp(services: s),
);

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  Clock.now = () => _evening;
  setUp(() => Clock.now = () => _evening);

  smokeTest(
    name: 'simmer',
    seed: mockSeed,
    app: (s) => SimmerApp(services: s),
  );

  testWidgets('scales servings and runs the cook timer', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Recipes'));
    await tester.open(find.text('Brown Butter Gnocchi').last);
    await tester.open(find.byTooltip('Increase'));
    await tester.scrollUntilVisible(
      find.text('750 g'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.open(find.text('Start cooking').last);
    await tester.open(find.text('Start timer'));
    Clock.now = () => _evening.add(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('07:58'), findsWidgets);
    await tester.open(find.text('Next step'));
    expect(find.text('07:58'), findsOneWidget, reason: 'timer keeps running');
    await _close(tester);
  });

  testWidgets('finishing tonight marks the meal and fills the journal', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _launch(tester);
    expect(find.text('2 more cooks this week'), findsOneWidget);
    await tester.open(find.text('Start cooking'));
    for (var i = 0; i < 3; i++) {
      await tester.open(find.text('Next step'));
    }
    await tester.open(find.text('Finish'));
    await tester.open(find.text('Save to journal'));
    expect(find.text('1 more cook this week'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsWidgets);
    await _close(tester);
  });

  testWidgets('deleting a planned meal can be undone', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Plan'));
    await tester.open(find.byTooltip('Options for Coconut Lentil Dal'));
    await tester.open(find.text('Remove'));
    expect(find.text('Coconut Lentil Dal'), findsNothing);
    await tester.open(find.text('Undo'));
    expect(find.text('Coconut Lentil Dal'), findsOneWidget);
    await _close(tester);
  });
}

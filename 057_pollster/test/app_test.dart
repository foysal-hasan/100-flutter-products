import 'package:pollster/app.dart';
import 'package:pollster/data/mock_seed.dart';
import 'package:pollster/domain/ballot.dart';

import 'support/test_app.dart';

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'pollster',
    seed: mockSeed,
    app: (s) => PollsterApp(services: s),
  );
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
}

void main() {
  smokeTest(
    name: 'pollster',
    seed: mockSeed,
    app: (s) => PollsterApp(services: s),
  );

  test('time left rounds down and ends at the deadline', () {
    final now = DateTime(2026);
    expect(timeLeft(now.add(const Duration(hours: 47)), now), '1d left');
    expect(timeLeft(now.add(const Duration(minutes: 59)), now), '60m left');
    expect(timeLeft(now, now), 'Closed');
  });

  testWidgets('voting reveals results and can be undone', (tester) async {
    await _launch(tester);
    expect(find.textContaining('%'), findsNothing);
    await tester.open(find.text('Always').first);
    expect(find.textContaining('%'), findsNWidgets(3));
    expect(find.textContaining('people agree with you'), findsOneWidget);
    await tester.tap(find.text('Withdraw'));
    await settle(tester);
    expect(find.textContaining('%'), findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.textContaining('%'), findsNWidgets(3));
    await _close(tester);
  });

  testWidgets('publishes a ranked poll and votes on it', (tester) async {
    await _launch(tester);
    await tester.tab(2);
    await tester.open(find.text('New poll'));
    await tester.enterText(find.byType(TextField).at(0), 'Best tea?');
    await tester.enterText(find.byType(TextField).at(1), 'Green');
    await tester.enterText(find.byType(TextField).at(2), 'green ');
    await tester.open(find.text('Publish poll'));
    expect(
      find.text('Answers must be different', skipOffstage: false),
      findsOneWidget,
    );
    await tester.enterText(find.widgetWithText(TextField, 'green '), 'Black');
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Ranked'),
      -200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await tester.open(find.text('Ranked'));
    await tester.open(find.text('Publish poll'));
    await tester.open(find.text('Black'));
    await tester.open(find.text('Green'));
    await tester.open(find.text('Vote'));
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Your vote is in'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('blocking an author hides their polls', (tester) async {
    await _launch(tester);
    const question = 'Window or aisle?';
    await tester.tab(1);
    await tester.enterText(find.byType(TextField).first, 'aisle window');
    await settle(tester);
    await tester.open(find.text(question));
    await tester.open(find.byTooltip('Poll options'));
    await tester.tap(find.text('Block Tomas Vega'));
    await settle(tester);
    await tester.tap(find.text('Block'));
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    expect(find.text(question), findsNothing);
    expect(find.text('No matching polls'), findsOneWidget);
    await _close(tester);
  });
}

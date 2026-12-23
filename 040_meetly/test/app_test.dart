import 'package:meetly/app.dart';
import 'package:meetly/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _launch(WidgetTester tester) => pumpTestApp(
  tester,
  name: 'meetly',
  seed: mockSeed,
  app: (s) => MeetlyApp(services: s),
);

Future<void> _tap(WidgetTester tester, Finder finder) => tester.open(finder);

void main() {
  smokeTest(
    name: 'meetly',
    seed: mockSeed,
    app: (s) => MeetlyApp(services: s),
  );

  testWidgets('records a decision in a meeting', (tester) async {
    await _launch(tester);
    await _tap(tester, find.text('Product weekly'));
    await _tap(tester, find.text('Add decision'));
    await tester.enterText(
      find.byKey(const ValueKey('item_text')),
      'Ship on Tuesday',
    );
    await settle(tester);
    await _tap(tester, find.text('Save'));
    expect(find.text('Ship on Tuesday'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('runs a meeting, parks a topic and writes minutes', (
    tester,
  ) async {
    await _launch(tester);
    await _tap(tester, find.text('Product weekly'));
    await _tap(tester, find.text('Start'));
    expect(find.text('Metrics'), findsWidgets);
    await _tap(tester, find.text('Done, next topic'));
    await _tap(tester, find.text('Park'));
    await tester.enterText(
      find.byKey(const ValueKey('park_text')),
      'Dark mode',
    );
    await settle(tester);
    await _tap(tester, find.text('Park it'));
    await _tap(tester, find.text('End'));
    await _tap(tester, find.widgetWithText(FilledButton, 'End'));
    expect(find.text('NOT COVERED'), findsOneWidget);
    expect(find.text('Dark mode (parked)'), findsOneWidget);
    await _tap(tester, find.text('Plan next'));
    expect(find.text('Dark mode'), findsOneWidget);
    await _tap(tester, find.text('Next week'));
    expect(find.text('Onboarding drop-off'), findsOneWidget);
    expect(find.text('Metrics'), findsNothing);
  });

  testWidgets('finishing an action can be undone', (tester) async {
    await _launch(tester);
    await _tap(tester, find.text('Follow-ups'));
    final row = find.text('Draft the pricing page');
    expect(row, findsOneWidget);
    await _tap(tester, find.byType(Checkbox));
    expect(row, findsNothing);
    await _tap(tester, find.text('Undo'));
    expect(row, findsOneWidget);
  });
}

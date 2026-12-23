import 'package:chatterbox/app.dart';
import 'package:chatterbox/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'chatterbox',
    seed: mockSeed,
    app: (s) => ChatterboxApp(services: s),
  );
}

/// Disposes the app so that pending replies and schedules are cancelled.
Future<void> finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  smokeTest(
    name: 'chatterbox',
    seed: mockSeed,
    app: (s) => ChatterboxApp(services: s),
  );

  testWidgets('sending a message gets a reply', (tester) async {
    await launch(tester);
    await tester.open(find.text('Priya Nair'));
    await tester.enterText(find.byType(TextField).last, 'Thank you');
    await tester.pump();
    await tester.tap(find.byTooltip('Send'));
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);
    expect(find.text('Thank you'), findsOneWidget);
    expect(find.text('Anytime!'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('blocking stops writing and hides the person', (tester) async {
    await launch(tester);
    await tester.open(find.text('Omar Haddad'));
    await tester.open(find.byTooltip('Chat info'));
    await tester.open(find.text('Block Omar Haddad'));
    await tester.tap(find.widgetWithText(FilledButton, 'Block'));
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    expect(find.text('You blocked Omar Haddad.'), findsOneWidget);
    expect(find.byTooltip('Send'), findsNothing);
    await tester.pageBack();
    await settle(tester);
    await tester.tab(1);
    expect(find.text('Omar Haddad').hitTestable(), findsNothing);
    await finish(tester);
  });

  testWidgets('a poll is posted, voted on and closed', (tester) async {
    await launch(tester);
    await tester.open(find.text('Priya Nair'));
    await tester.tap(find.byTooltip('Attach or schedule'));
    await settle(tester);
    await tester.open(find.text('Poll'));
    await tester.open(find.text('Send poll'));
    expect(find.text('Ask a question'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'Lunch?');
    await tester.enterText(find.byType(TextField).at(1), 'Soup');
    await tester.enterText(find.byType(TextField).at(2), 'Toast');
    await tester.open(find.text('Send poll'));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('1 vote'), findsOneWidget);
    await tester.open(find.text('Toast'));
    expect(find.text('2 votes'), findsOneWidget);
    await tester.open(find.text('Close poll'));
    expect(find.text('Final result'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('accepting a request opens the composer', (tester) async {
    await launch(tester);
    await tester.open(find.text('Message requests'));
    await tester.open(find.text('Tomas Rivera'));
    expect(find.byTooltip('Send'), findsNothing);
    await tester.open(find.text('Accept'));
    expect(find.byTooltip('Send'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('deleting a message can be undone', (tester) async {
    await launch(tester);
    await tester.open(find.text('Priya Nair'));
    final message = find.text('Reading now');
    await tester.longPress(message);
    await settle(tester);
    await tester.open(find.text('Delete for me'));
    expect(message, findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(message, findsOneWidget);
    await finish(tester);
  });
}

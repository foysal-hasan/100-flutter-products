import 'package:bookclub/app.dart';
import 'package:bookclub/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'bookclub',
    seed: mockSeed,
    app: (s) => BookClubApp(services: s),
  );
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
}

void main() {
  smokeTest(
    name: 'bookclub',
    seed: mockSeed,
    app: (s) => BookClubApp(services: s),
  );

  testWidgets('logs pages and takes them back', (tester) async {
    await _launch(tester);
    expect(find.text('Page 236'), findsOneWidget);
    await tester.open(find.text('+10'));
    expect(find.text('Page 246'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Page 236'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('reading further opens a covered post', (tester) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.open(find.text('The Slow Chapter'));
    await tester.open(find.text('Talk'));
    expect(find.text('Opens when you reach page 390'), findsOneWidget);
    expect(find.textContaining('conversation at the harbour'), findsNothing);
    await tester.open(find.text('Read'));
    await tester.open(find.byTooltip('Set page'));
    await tester.enterText(find.byType(TextFormField), '200');
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.text('You are already on page 236'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '395');
    await tester.tap(find.text('Save'));
    await settle(tester);
    await tester.drag(
      find.byType(Scrollable).hitTestable().first,
      const Offset(0, 1200),
    );
    await settle(tester);
    await tester.open(find.text('Talk'));
    expect(find.textContaining('conversation at the harbour'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('a host closes the vote and starts the winner', (tester) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.open(find.text('The Slow Chapter'));
    await tester.open(find.text('Next book'));
    await tester.open(find.textContaining('Close the vote'));
    await tester.tap(find.text('Start reading'));
    await settle(tester);
    expect(find.text('Nothing nominated yet'), findsOneWidget);
    await tester.open(find.text('Read'));
    expect(find.textContaining('Now reading'), findsOneWidget);
    expect(find.text('Now reading The Salt Orchard'), findsNothing);
    await _close(tester);
  });
}

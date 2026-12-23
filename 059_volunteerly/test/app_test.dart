import 'package:volunteerly/app.dart';
import 'package:volunteerly/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'volunteerly',
    seed: mockSeed,
    app: (s) => VolunteerlyApp(services: s),
  );
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
}

void main() {
  smokeTest(
    name: 'volunteerly',
    seed: mockSeed,
    app: (s) => VolunteerlyApp(services: s),
  );

  testWidgets('confirming a shift adds hours and tells the crew', (
    tester,
  ) async {
    await _launch(tester);
    expect(find.text('34.5'), findsOneWidget);
    await tester.tab(2);
    await tester.open(find.text('Confirm hours'));
    await tester.tap(find.byTooltip('More'));
    await tester.tap(find.byTooltip('More'));
    await tester.enterText(find.byType(TextField), 'Found a first edition.');
    await tester.open(find.text('Hand in hours'));
    await tester.tab(0);
    expect(find.text('37'), findsOneWidget);
    await tester.tab(3);
    await tester.open(find.text('Found a first edition.'));
    await _close(tester);
  });

  testWidgets('books a shift and gives the place up again', (tester) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.enterText(find.byType(TextField).first, 'food boxes');
    await settle(tester);
    await tester.open(find.text('Pack weekend food boxes'));
    await tester.open(find.text('Join'));
    expect(find.text('Booked'), findsOneWidget);
    await tester.open(find.text('Booked'));
    await tester.open(find.text('Give up my place'));
    await tester.tap(find.text('Give up place'));
    await settle(tester);
    expect(find.text('You gave up this place.'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Give up my place'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('a full shift offers the waiting list', (tester) async {
    await _launch(tester);
    await tester.tab(1);
    await tester.enterText(find.byType(TextField).first, 'homework');
    await settle(tester);
    await tester.open(find.text('Homework club helper'));
    await tester.open(find.text('Wait'));
    expect(find.text('Number 3'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('blocking a crew member hides their updates', (tester) async {
    await _launch(tester);
    await tester.tab(3);
    await tester.open(find.text('Rick Dalton'));
    await tester.open(find.byTooltip('Member options'));
    await tester.tap(find.text('Block'));
    await settle(tester);
    await tester.tap(find.text('Block').last);
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    expect(find.text('Rick Dalton', skipOffstage: false), findsNothing);
    await _close(tester);
  });
}

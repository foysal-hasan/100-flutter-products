import 'package:meetcircle/app.dart';
import 'package:meetcircle/data/mock_seed.dart';
import 'package:meetcircle/domain/meetup.dart';
import 'package:meetcircle/presentation/cubits/events_cubit.dart';

import 'support/test_app.dart';

Future<void> launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'meetcircle',
    seed: mockSeed,
    app: (s) => MeetcircleApp(services: s),
  );
}

Future<void> finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

EventsCubit eventsOf(WidgetTester tester) =>
    tester.element(find.byType(Scaffold).last).read<EventsCubit>();

void main() {
  smokeTest(
    name: 'meetcircle',
    seed: mockSeed,
    app: (s) => MeetcircleApp(services: s),
  );

  testWidgets('joining with a guest, then leaving and undoing', (tester) async {
    await launch(tester);
    await tester.open(find.text('Street Food Crawl'));
    await tester.open(find.text('Join'));
    await tester.open(find.byTooltip('Increase'));
    await tester.open(find.text('I am going'));
    expect(find.text('You and 1 guest'), findsOneWidget);
    await tester.open(find.text('Leave'));
    expect(find.text('Join'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('You and 1 guest'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('a full event offers the waitlist', (tester) async {
    await launch(tester);
    await tester.open(find.text('Board Game Marathon'));
    await tester.open(find.text('Join waitlist'));
    await tester.open(find.widgetWithText(FilledButton, 'Join waitlist').last);
    expect(find.text('Number 2 in line'), findsOneWidget);
    await finish(tester);
  });

  testWidgets('hosting and cancelling an event', (tester) async {
    await launch(tester);
    await tester.open(find.text('Host'));
    await tester.open(find.text('Publish'));
    await tester.scrollUntilVisible(
      find.text('Required').first,
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byType(TextFormField).at(0), 'Kite Morning');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Wind and string.',
    );
    await tester.open(find.text('Publish'));
    expect(find.text('You are hosting'), findsOneWidget);
    await tester.open(find.byTooltip('Event options'));
    await tester.open(find.text('Cancel event'));
    await tester.enterText(find.byType(TextFormField).last, 'No wind');
    await tester.open(find.text('Cancel event').last);
    expect(find.text('No wind'), findsOneWidget);
    final Meetup created = eventsOf(tester).items.first;
    expect(created.isCancelled, isTrue);
    await finish(tester);
  });

  testWidgets('a join request is accepted', (tester) async {
    await launch(tester);
    await tester.tab(2);
    await tester.open(find.text('Half-Finished Club'));
    await tester.open(find.text('Accept'));
    expect(find.text('A chess clock that insults you.'), findsNothing);
    await finish(tester);
  });
}

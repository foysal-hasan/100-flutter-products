import 'support/test_app.dart';
import 'package:wanderly/app.dart';
import 'package:wanderly/data/mock_seed.dart';
import 'package:wanderly/domain/trip.dart';

void main() {
  smokeTest(
    name: 'wanderly',
    seed: mockSeed,
    app: (s) => WanderlyApp(services: s),
  );

  final trip = Trip(
    id: 't',
    title: 'Test',
    place: 'Here',
    start: DateTime(2026, 1, 30),
    days: 3,
    budget: 100,
    color: 0xFF000000,
    activities: const [
      Activity(
        id: 'b',
        day: 0,
        minutes: 900,
        title: 'B',
        kind: ActivityKind.food,
        cost: 30,
      ),
      Activity(
        id: 'a',
        day: 0,
        minutes: 600,
        title: 'A',
        kind: ActivityKind.sight,
        cost: 90,
      ),
    ],
    packing: const [PackingItem(id: 'p', name: 'Hat')],
  );

  test('budget totals reflect planned activities', () {
    expect(trip.planned, 120);
    expect(trip.remaining, -20);
    expect(trip.costOf(ActivityKind.food), 30);
  });

  test('agenda is sorted and the end date crosses months', () {
    expect(trip.agenda(0).map((a) => a.id), ['a', 'b']);
    expect(trip.end, DateTime(2026, 2));
  });

  test('packing toggles', () => expect(trip.togglePacked('p').packedRatio, 1));

  testWidgets('adds an activity to a trip', (tester) async {
    await pumpTestApp(
      tester,
      name: 'wanderly',
      seed: mockSeed,
      app: (s) => WanderlyApp(services: s),
    );
    await tester.tap(find.text('Spring in Kyoto'));
    await settle(tester);
    await tester.tap(find.text('Add activity'));
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('activityTitle')),
      'Tea ceremony',
    );
    await tester.ensureVisible(find.text('Save activity'));
    await settle(tester);
    await tester.tap(find.text('Save activity'));
    await settle(tester);
    expect(find.text('Tea ceremony', skipOffstage: false), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('paying a booking adds it to the trip spending', (tester) async {
    await pumpTestApp(
      tester,
      name: 'wanderly',
      seed: mockSeed,
      app: (s) => WanderlyApp(services: s),
    );
    await tester.tap(find.text('Bookings'));
    await settle(tester);
    await tester.tap(find.text('Willow House'));
    await settle(tester);
    await tester.open(find.text('Mark as paid'));
    expect(find.text('Mark as unpaid'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tester.tap(find.text('Spending'));
    await settle(tester);
    await tester.open(find.text('See all'));
    expect(find.text('Willow House'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a removed activity can be brought back', (tester) async {
    await pumpTestApp(
      tester,
      name: 'wanderly',
      seed: mockSeed,
      app: (s) => WanderlyApp(services: s),
    );
    await tester.tap(find.text('Spring in Kyoto'));
    await settle(tester);
    await tester.open(find.text('Welcome dinner'));
    await tester.tap(find.byTooltip('Remove activity'));
    await settle(tester);
    expect(find.text('Welcome dinner', skipOffstage: false), findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Welcome dinner', skipOffstage: false), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}

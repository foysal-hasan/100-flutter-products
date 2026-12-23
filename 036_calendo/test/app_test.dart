import 'package:calendo/app.dart';
import 'package:calendo/data/mock_seed.dart';
import 'package:calendo/domain/event.dart';
import 'package:calendo/domain/timeline.dart';

import 'support/test_app.dart';

CalendarEvent _at(String id, int from, int to) => CalendarEvent(
  id: id,
  title: id,
  calendarId: 'c',
  start: DateTime(2026, 5, 4, from),
  end: DateTime(2026, 5, 4, to),
);

Future<void> _launch(WidgetTester tester) => pumpTestApp(
  tester,
  name: 'calendo',
  seed: mockSeed,
  app: (s) => CalendoApp(services: s),
);

void main() {
  smokeTest(
    name: 'calendo',
    seed: mockSeed,
    app: (s) => CalendoApp(services: s),
  );

  test('back-to-back events do not conflict but overlaps do', () {
    final a = _at('a', 9, 10);
    expect(conflictsFor(a, [a, _at('b', 10, 11)]), isEmpty);
    expect(conflictsFor(a, [_at('c', 8, 12)]).single.id, 'c');
  });

  test('month grid starts on the chosen weekday and covers the month', () {
    final grid = monthGrid(DateTime(2026, 2));
    expect(grid, hasLength(42));
    expect(grid.first.weekday, DateTime.monday);
    expect(grid, contains(DateTime(2026, 2, 28)));
    expect(
      monthGrid(DateTime(2026, 2), weekStart: DateTime.sunday).first,
      DateTime(2026, 2),
    );
  });

  test('overlapping events share columns, later ones do not', () {
    final placed = layoutDay([
      _at('a', 9, 12),
      _at('b', 10, 11),
      _at('c', 11, 12),
      _at('d', 13, 14),
    ]);
    expect(
      [for (final p in placed) (p.event.id, p.lane, p.lanes)],
      [('a', 0, 2), ('b', 1, 2), ('c', 1, 2), ('d', 0, 1)],
    );
  });

  testWidgets('creates an event and warns about the conflict', (tester) async {
    await _launch(tester);
    await tester.tap(find.byTooltip('New event').first);
    await settle(tester);
    await tester.tap(find.textContaining('Full form'));
    await settle(tester);
    expect(find.textContaining('Overlaps Design critique'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('title')), 'Budget sync');
    await tester.tap(find.text('Save event'));
    await settle(tester);
    await tester.tap(find.byTooltip('Search events').first);
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'budget sync');
    await settle(tester);
    expect(find.text('Budget sync'), findsWidgets);
  });

  testWidgets('quick add understands a sentence', (tester) async {
    await _launch(tester);
    await tester.tap(find.byTooltip('New event').first);
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('quick_text')),
      'Swim every saturday 8am at City Baths',
    );
    await settle(tester);
    expect(find.text('Every week on Sat'), findsOneWidget);
    await tester.tap(find.text('Add event'));
    await settle(tester);
    await tester.tap(find.text('Agenda').first);
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Swim'),
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    expect(find.textContaining('City Baths'), findsWidgets);
  });

  testWidgets('deleting one repeat can be undone', (tester) async {
    await _launch(tester);
    await tester.tap(find.text('Calendars').first);
    await settle(tester);
    await tester.tap(find.text('Health'));
    await settle(tester);
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(800, 4800);
    addTearDown(tester.view.reset);
    await settle(tester);
    final before = find.text('Yoga').evaluate().length;
    await tester.tap(find.text('Yoga').first);
    await settle(tester);
    await tester.tap(find.byTooltip('Delete event'));
    await settle(tester);
    await tester.tap(find.text('This event only'));
    await settle(tester);
    expect(find.text('Yoga'), findsNWidgets(before - 1));
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Yoga'), findsNWidgets(before));
  });

  testWidgets('accepting an invitation clears it from the inbox', (
    tester,
  ) async {
    await _launch(tester);
    await tester.tap(find.text('Inbox').first);
    await settle(tester);
    expect(find.text('Accept'), findsNWidgets(2));
    await tester.tap(find.text('Accept').first);
    await settle(tester);
    expect(find.text('Accept'), findsOneWidget);
  });
}

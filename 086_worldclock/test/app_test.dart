import 'package:worldclock/app.dart';
import 'package:worldclock/data/city_catalog.dart';
import 'package:worldclock/data/mock_seed.dart';
import 'package:worldclock/domain/alarm.dart';
import 'package:worldclock/domain/clock_change.dart';
import 'package:worldclock/domain/meeting.dart';
import 'package:worldclock/domain/notice.dart';
import 'package:worldclock/domain/person.dart';
import 'package:worldclock/domain/sun.dart';
import 'package:worldclock/domain/timing.dart';

import 'support/test_app.dart';

Future<void> _launch(WidgetTester tester) async {
  await pumpTestApp(
    tester,
    name: 'worldclock',
    seed: mockSeed,
    app: (s) => WorldClockApp(services: s),
  );
  await settle(tester);
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  smokeTest(
    name: 'worldclock',
    seed: mockSeed,
    app: (s) => WorldClockApp(services: s),
  );

  final london = catalogCity('london');
  final newYork = catalogCity('new-york');
  final sydney = catalogCity('sydney');
  final tokyo = catalogCity('tokyo');

  group('daylight saving', () {
    test('follows the regional calendar', () {
      expect(london.offsetAt(DateTime.utc(2026, 7)), 60);
      expect(london.offsetAt(DateTime.utc(2026, 12)), 0);
      expect(london.isDst(DateTime.utc(2026, 3, 29, 0, 59)), isFalse);
      expect(london.isDst(DateTime.utc(2026, 3, 29, 1)), isTrue);
      expect(sydney.offsetAt(DateTime.utc(2026)), 660);
      final auckland = catalogCity('auckland');
      expect(auckland.offsetAt(DateTime.utc(2026, 1)), 780);
      expect(auckland.offsetAt(DateTime.utc(2026, 6)), 720);
    });

    test('wall time in the spring gap moves forward', () {
      final utc = newYork.toUtc(DateTime.utc(2026, 3, 8, 2, 30));
      expect(newYork.timeAt(utc), DateTime.utc(2026, 3, 8, 3, 30));
    });

    test('wall time that repeats in autumn uses the first occurrence', () {
      final utc = newYork.toUtc(DateTime.utc(2026, 11, 1, 1, 30));
      expect(utc, DateTime.utc(2026, 11, 1, 5, 30));
    });

    test('finds the next change with its wall-clock times', () {
      final change = nextClockChange(london, DateTime.utc(2026, 1, 10))!;
      expect(change.at, DateTime.utc(2026, 3, 29, 1));
      expect(change.wallBefore.hour, 1);
      expect(change.wallAfter.hour, 2);
      expect(change.isForward, isTrue);
      expect(nextClockChange(tokyo, DateTime.utc(2026)), isNull);
    });
  });

  group('sun', () {
    test('sunrise in London at midsummer is close to the almanac', () {
      final sun = SunDay.of(london, DateTime.utc(2026, 6, 21));
      final expected = DateTime.utc(2026, 6, 21, 3, 43);
      expect(sun.sunrise!.difference(expected).inMinutes.abs(), lessThan(4));
      expect(sun.daylight.inMinutes, closeTo(998, 6));
    });

    test('Tromso has polar night and midnight sun', () {
      final tromso = catalogCity('tromso');
      expect(
        SunDay.of(tromso, DateTime.utc(2026, 12, 21)).isPolarNight,
        isTrue,
      );
      expect(SunDay.of(tromso, DateTime.utc(2026, 6, 21)).isPolarDay, isTrue);
    });

    test('daylight flips between London and Sydney', () {
      final noon = DateTime.utc(2026, 1, 15, 12);
      expect(isDaylight(london, noon), isTrue);
      expect(isDaylight(sydney, noon), isFalse);
    });
  });

  group('availability', () {
    const nurse = Person(
      id: 'n',
      name: 'Night',
      role: 'Nurse',
      cityId: 'london',
      workStart: 22 * 60,
      workEnd: 6 * 60,
      workdays: [5],
    );

    test('a night shift runs into the next morning', () {
      // Friday 9 January 2026.
      expect(
        nurse.availabilityAt(london, DateTime.utc(2026, 1, 9, 23)),
        Availability.working,
      );
      expect(
        nurse.availabilityAt(london, DateTime.utc(2026, 1, 10, 5, 59)),
        Availability.working,
      );
      expect(
        nurse.availabilityAt(london, DateTime.utc(2026, 1, 10, 6)),
        Availability.asleep,
      );
    });

    test('the next shift skips days off', () {
      const person = Person(id: 'a', name: 'A', role: 'R', cityId: 'london');
      final friday = DateTime.utc(2026, 1, 9, 18);
      expect(person.nextShift(london, friday), DateTime.utc(2026, 1, 12, 9));
      expect(
        person.availabilityAt(london, DateTime.utc(2026, 1, 10, 12)),
        Availability.dayOff,
      );
    });
  });

  group('meetings', () {
    const a = Person(id: 'a', name: 'A', role: 'R', cityId: 'london');
    const b = Person(id: 'b', name: 'B', role: 'R', cityId: 'new-york');

    test('best slot puts both people at work', () {
      final slots = rankSlots(
        people: [(person: a, city: london), (person: b, city: newYork)],
        home: london,
        day: DateTime.utc(2026, 1, 13),
        duration: const Duration(hours: 1),
      );
      expect(slots.first.start, DateTime.utc(2026, 1, 13, 14));
      expect(slots.first.working, 2);
      expect(slots, hasLength(48));
    });

    test('a slot counts as outside work when it runs past the end', () {
      final slot = scoreSlot(
        [(person: a, city: london)],
        DateTime.utc(2026, 1, 13, 16, 30),
        const Duration(hours: 1),
      );
      expect(slot.fits.single, Availability.offHours);
    });

    test('past slots are left out', () {
      final slots = rankSlots(
        people: [(person: a, city: london)],
        home: london,
        day: DateTime.utc(2026, 1, 13),
        duration: const Duration(minutes: 30),
        notBefore: DateTime.utc(2026, 1, 13, 23, 10),
      );
      expect(slots.single.start, DateTime.utc(2026, 1, 13, 23, 30));
    });

    final weekly = Meeting(
      id: 'm',
      title: 'Sync',
      startUtc: DateTime.utc(2026, 3, 2, 10),
      durationMinutes: 30,
      anchorCityId: 'london',
      repeat: MeetingRepeat.weekly,
    );

    test('a repeating meeting keeps its anchor time across clock changes', () {
      final starts = weekly.upcoming(london, DateTime.utc(2026, 3, 20));
      expect(starts[0], DateTime.utc(2026, 3, 23, 10));
      expect(starts[1], DateTime.utc(2026, 3, 30, 9));
      expect(
        firstShift(weekly, london, tokyo, DateTime.utc(2026, 3, 3)),
        DateTime.utc(2026, 3, 30, 9),
      );
      expect(
        firstShift(weekly, london, london, DateTime.utc(2026, 3, 3)),
        isNull,
      );
    });

    test('a meeting in progress is still the next one', () {
      expect(
        weekly.nextStart(london, DateTime.utc(2026, 3, 9, 10, 20)),
        DateTime.utc(2026, 3, 9, 10),
      );
      expect(
        weekly.nextStart(london, DateTime.utc(2026, 3, 9, 10, 30)),
        DateTime.utc(2026, 3, 16, 10),
      );
    });

    test('conflicts include overlaps but not back-to-back meetings', () {
      List<Meeting> at(DateTime start) => conflictsWith(
        start: start,
        duration: const Duration(minutes: 30),
        others: [weekly],
        cityOf: catalogCity,
      );
      expect(at(DateTime.utc(2026, 3, 9, 10, 15)), [weekly]);
      expect(at(DateTime.utc(2026, 3, 9, 10, 30)), isEmpty);
      expect(at(DateTime.utc(2026, 3, 9, 9, 30)), isEmpty);
    });

    test('notices cover soon meetings, shifts and clock changes', () {
      final notices = buildNotices(
        now: DateTime.utc(2026, 3, 22, 12),
        cities: [london, tokyo],
        people: const [a],
        meetings: [weekly],
        home: tokyo,
        cityOf: catalogCity,
        clock: Fmt.time,
      );
      expect(notices.map((n) => n.kind), [
        NoticeKind.meetingSoon,
        NoticeKind.clockChange,
        NoticeKind.meetingShift,
      ]);
      expect(notices.last.body, contains('18:00'));
    });
  });

  group('alarms', () {
    const alarm = Alarm(
      id: 'a',
      label: 'Open',
      hour: 8,
      minute: 0,
      cityId: 'london',
      weekdays: [1, 2, 3, 4, 5],
    );

    test('skips to the next chosen weekday', () {
      expect(
        alarm.nextRing(london, DateTime.utc(2026, 1, 9, 8)),
        DateTime.utc(2026, 1, 12, 8),
      );
    });

    test('labels repeat days and waiting time', () {
      expect(weekdaysLabel(const [7, 6]), 'Weekends');
      expect(weekdaysLabel(const [3, 1]), 'Mon, Wed');
      final now = DateTime.utc(2026, 1, 9, 8);
      expect(untilLabel(now, now.add(const Duration(seconds: 30))), 'in 1 min');
      expect(
        untilLabel(now, now.add(const Duration(minutes: 370))),
        'in 6 h 10 min',
      );
    });
  });

  test('countdown pauses, extends and never goes below zero', () {
    final now = DateTime.utc(2026);
    final timer = const Countdown(
      id: 't',
      label: 'Tea',
      total: Duration(minutes: 3),
      remaining: Duration(minutes: 3),
    ).start(now);
    final later = now.add(const Duration(minutes: 1));
    expect(timer.pause(later).remaining, const Duration(minutes: 2));
    expect(timer.addMinute(later).leftAt(later), const Duration(minutes: 3));
    expect(timer.leftAt(now.add(const Duration(hours: 1))), Duration.zero);
  });

  testWidgets('adds a city, then undoes its removal', (tester) async {
    await _launch(tester);
    await tester.tap(find.byTooltip('Add city'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'reykjavik');
    await settle(tester);
    await tester.tap(find.text('Reykjavik'));
    await settle(tester);
    expect(find.text('12 cities'), findsOneWidget);

    final card = find.text('Reykjavik');
    await tester.scrollUntilVisible(
      card,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(card);
    await settle(tester);
    await tester.tap(card);
    await settle(tester);
    await tester.tap(find.byTooltip('Remove city'));
    await settle(tester);
    expect(find.text('Reykjavik removed'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Reykjavik'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('plans a meeting from a suggested slot', (tester) async {
    tester.view
      ..physicalSize = const Size(1200, 2600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _launch(tester);
    await tester.tap(find.text('Meetings'));
    await settle(tester);
    await tester.tap(find.text('Find a time'));
    await settle(tester);
    await tester.tap(find.text('Save meeting'));
    await settle(tester);
    expect(find.text('Required'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Launch check');
    await tester.tap(find.text('Just you'));
    await settle(tester);
    await tester.tap(find.text('Leonie Vogt'));
    await settle(tester);
    await tester.tap(find.text('Invite 1'));
    await settle(tester);
    expect(find.text('You and 1'), findsOneWidget);
    await tester.tap(find.text('Save meeting'));
    await settle(tester);
    expect(find.text('Launch check'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('stopwatch keeps running after leaving the page', (tester) async {
    await _launch(tester);
    await tester.tap(find.text('Tools'));
    await settle(tester);
    await tester.tap(find.text('Stopwatch'));
    await settle(tester);
    await tester.tap(find.text('Start'));
    await settle(tester);
    await tester.tap(find.text('Lap'));
    await settle(tester);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.text('Running, lap 2'), findsOneWidget);
    await _close(tester);
  });
}

import 'package:calendo/data/mappers.dart';
import 'package:calendo/domain/availability.dart';
import 'package:calendo/domain/calendar_prefs.dart';
import 'package:calendo/domain/contact.dart';
import 'package:calendo/domain/event.dart';
import 'package:calendo/domain/event_search.dart';
import 'package:calendo/domain/ics.dart';
import 'package:calendo/domain/inbox.dart';
import 'package:calendo/domain/insights.dart';
import 'package:calendo/domain/quick_add.dart';
import 'package:calendo/domain/recurrence.dart';
import 'package:calendo/domain/series.dart';
import 'package:flutter_test/flutter_test.dart';

/// Monday 4 May 2026.
CalendarEvent _event({
  String id = 'a',
  int day = 4,
  int hour = 9,
  int minutes = 60,
  Recurrence rule = Recurrence.never,
  Map<String, Rsvp> guests = const {},
  List<int> reminders = const [],
  String organizer = '',
  Rsvp response = Rsvp.accepted,
}) => CalendarEvent(
  id: id,
  title: 'Event $id',
  calendarId: 'work',
  start: DateTime(2026, 5, day, hour),
  end: DateTime(2026, 5, day, hour, minutes),
  recurrence: rule,
  guests: guests,
  reminders: reminders,
  organizerId: organizer,
  response: response,
);

List<int> _days(CalendarEvent e, {int until = 32}) => occurrencesBetween(
  [e],
  DateTime(2026, 5),
  DateTime(2026, 5, until),
).map((o) => o.start.day).toList();

void main() {
  group('recurrence', () {
    test('weekly rule honours weekdays and interval', () {
      final e = _event(
        rule: const Recurrence(
          frequency: Frequency.weekly,
          interval: 2,
          weekdays: {1, 3},
        ),
      );
      expect(_days(e), [4, 6, 18, 20]);
    });

    test('monthly on the 31st skips short months', () {
      final starts = const Recurrence(
        frequency: Frequency.monthly,
      ).starts(DateTime(2026, 1, 31, 8)).take(4);
      expect(starts.map((s) => s.month), [1, 3, 5, 7]);
    });

    test('until is inclusive and count is exact', () {
      const daily = Recurrence(frequency: Frequency.daily);
      expect(_days(_event(rule: daily.endingOn(DateTime(2026, 5, 6)))), [
        4,
        5,
        6,
      ]);
      expect(_days(_event(rule: daily.withCount(2))), [4, 5]);
    });
  });

  group('series edits', () {
    final series = _event(
      rule: const Recurrence(frequency: Frequency.daily, count: 5),
    );
    final third = DateTime(2026, 5, 6, 9);

    test('one occurrence splits off and undo restores the series', () {
      final change = editOccurrence(
        series: series,
        occurrence: third,
        edited: series.at(DateTime(2026, 5, 6, 15)),
        scope: EditScope.one,
        newId: 'b',
      );
      expect(_days(change.updated.single), [4, 5, 7, 8]);
      expect(change.created.single.recurrence.repeats, isFalse);
      expect(change.created.single.start.hour, 15);
      expect(change.inverse.deleted.single.id, 'b');
      expect(change.inverse.updated.single, series);
    });

    test('future edits keep the total number of occurrences', () {
      final change = editOccurrence(
        series: series,
        occurrence: third,
        edited: series.at(DateTime(2026, 5, 6, 11)),
        scope: EditScope.future,
        newId: 'b',
      );
      expect(_days(change.updated.single), [4, 5]);
      expect(_days(change.created.single), [6, 7, 8]);
    });

    test('editing all shifts the start and the skipped days', () {
      final skipped = series.copyWith(excluded: [DateTime(2026, 5, 5)]);
      final change = editOccurrence(
        series: skipped,
        occurrence: third,
        edited: skipped.at(DateTime(2026, 5, 7, 10)),
        scope: EditScope.all,
        newId: 'b',
      );
      expect(_days(change.updated.single), [5, 7, 8, 9]);
      expect(change.created, isEmpty);
    });

    test('deleting the last remaining day deletes the record', () {
      final last = _event(
        rule: const Recurrence(frequency: Frequency.daily, count: 1),
      );
      final change = deleteOccurrence(
        series: last,
        occurrence: last.start,
        scope: EditScope.one,
      );
      expect(change.deleted.single, last);
    });
  });

  group('quick add', () {
    // Wednesday.
    final now = DateTime(2026, 5, 6, 10, 30);
    test('reads title, day, time and place', () {
      final e = parseQuickEvent(
        'Lunch with Imani tomorrow 1pm at Fern & Fig',
        now,
      );
      expect(e.title, 'Lunch with Imani');
      expect(e.start, DateTime(2026, 5, 7, 13));
      expect(e.end, DateTime(2026, 5, 7, 14));
      expect(e.location, 'Fern & Fig');
    });

    test('reads ranges that cross noon and durations', () {
      final range = parseQuickEvent('Workshop fri 11-1pm', now);
      expect(range.start, DateTime(2026, 5, 8, 11));
      expect(range.end, DateTime(2026, 5, 8, 13));
      final long = parseQuickEvent('Deep work 14:00 for 90 min', now);
      expect(long.title, 'Deep work');
      expect(long.end.difference(long.start).inMinutes, 90);
    });

    test('a time already past today moves to tomorrow', () {
      expect(parseQuickEvent('Run 7am', now).start, DateTime(2026, 5, 7, 7));
    });

    test('without a time the event is all day, past dates roll over', () {
      final e = parseQuickEvent('Conference 3 mar', now);
      expect(e.allDay, isTrue);
      expect(e.start, DateTime(2027, 3, 3));
    });

    test('repeats start on a matching weekday', () {
      final e = parseQuickEvent('Swim every sat 8am', now);
      expect(e.title, 'Swim');
      expect(e.start, DateTime(2026, 5, 9, 8));
      expect(e.recurrence.weekdays, {6});
    });
  });

  test('suggested times avoid events, guests and the past', () {
    final slots = suggestTimes(
      occurrences: [_event(hour: 10)],
      guests: const [
        Contact(
          id: 'p',
          name: 'P',
          email: 'p@example.com',
          busy: [BusyBlock(1, 12 * 60, 17 * 60)],
        ),
      ],
      firstDay: DateTime(2026, 5, 4),
      days: 1,
      duration: const Duration(minutes: 30),
      prefs: const CalendarPrefs(),
      now: DateTime(2026, 5, 4, 9, 10),
    );
    expect(slots.map((s) => (s.start.hour, s.start.minute)), [
      (9, 30),
      (11, 0),
      (11, 30),
    ]);
  });

  test('insights count overlaps once and find the longest gap', () {
    final week = weekInsights(
      occurrences: [
        _event(),
        _event(id: 'b', guests: {'p': Rsvp.accepted}),
        _event(id: 'c', day: 5, response: Rsvp.declined),
      ],
      weekStart: DateTime(2026, 5, 4),
      prefs: const CalendarPrefs(),
    );
    expect(week.byDay.first, 60);
    expect(week.byCalendar['work'], 120);
    expect(week.withPeople, 60);
    expect(week.busiest, 0);
    expect(week.freeWork, 5 * 480 - 60);
    expect(week.longestFocus!.start.day, 5);
  });

  test('inbox reports each notice once and respects dismissals', () {
    final now = DateTime(2026, 5, 4, 8, 45);
    final events = [
      _event(reminders: [30], guests: {'p': Rsvp.pending}),
      _event(id: 'b'),
      _event(id: 'i', day: 7, organizer: 'p', response: Rsvp.pending),
    ];
    final notices = buildInbox(events, now: now);
    expect(notices.map((n) => n.kind), [
      NoticeKind.invitation,
      NoticeKind.reminder,
      NoticeKind.conflict,
      NoticeKind.awaiting,
    ]);
    expect(
      buildInbox(events, now: now, dismissed: {notices[1].id}),
      hasLength(3),
    );
  });

  test('search matches guests and combines filters', () {
    final events = [
      _event(guests: {'p': Rsvp.accepted}),
      _event(id: 'b', day: 6),
    ];
    final now = DateTime(2026, 5, 5);
    const names = {'p': 'Priya Raman'};
    expect(
      const EventQuery(
        text: 'priya',
        period: SearchPeriod.past,
      ).apply(events, now: now, guestNames: names).single.id,
      'a',
    );
    expect(const EventQuery().apply(events, now: now).single.id, 'b');
    final daily = _event(
      rule: const Recurrence(frequency: Frequency.daily, count: 9),
    );
    final all = occurrencesBetween([daily], DateTime(2026, 5), DateTime(2027));
    expect(const EventQuery().apply(all, now: now).single.start.day, 5);
  });

  test('iCalendar export and import round-trips', () {
    final event =
        _event(
          rule: const Recurrence(
            frequency: Frequency.weekly,
            weekdays: {1, 5},
            count: 6,
          ),
        ).copyWith(
          notes: 'Line one\nwith, commas; and more',
          excluded: [DateTime(2026, 5, 8)],
        );
    final text = toIcs(
      const EventCalendar(id: 'work', name: 'Work', color: 0),
      [event],
    );
    final copy = fromIcs(text, calendarId: 'work', newId: () => 'a').single;
    expect(copy.notes, event.notes);
    expect(copy.recurrence, event.recurrence);
    expect(_days(copy), _days(event));
    expect(
      fromIcs('not a calendar', calendarId: 'w', newId: () => ''),
      isEmpty,
    );
  });

  test('events survive the JSON mapping', () {
    final event = _event(
      rule: Recurrence(frequency: Frequency.monthly, until: DateTime(2027)),
      guests: {'p': Rsvp.maybe},
      reminders: [10],
      organizer: 'p',
      response: Rsvp.declined,
    );
    expect(eventFromJson(eventToJson(event)), event);
  });
}

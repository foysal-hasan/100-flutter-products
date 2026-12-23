import 'package:flutter_test/flutter_test.dart';
import 'package:meetly/data/repositories.dart';
import 'package:meetly/domain/follow_ups.dart';
import 'package:meetly/domain/inbox.dart';
import 'package:meetly/domain/live_session.dart';
import 'package:meetly/domain/meeting.dart';
import 'package:meetly/domain/meeting_insights.dart';
import 'package:meetly/domain/minutes.dart';
import 'package:meetly/domain/scheduling.dart';

void main() {
  /// Monday.
  final day = DateTime(2026, 5, 4, 10);
  final meeting = Meeting(
    id: 'm',
    title: 'Sync',
    start: day,
    attendees: const ['me', 'a'],
    agenda: const [
      AgendaItem(id: '1', text: 'x', done: true),
      AgendaItem(id: '2', text: 'y', minutes: 15, ownerId: 'a'),
      AgendaItem(id: '3', text: 'z'),
    ],
    actions: [ActionItem(id: 'a', text: 'Do', ownerId: 'me', due: day)],
    decisions: const [Decision(id: 'd', text: 'Go', reason: 'Because')],
    parked: const ['later'],
  );

  test('actions become overdue the day after they are due', () {
    expect(overdueCount([meeting], DateTime(2026, 5, 4, 23)), 0);
    expect(overdueCount([meeting], DateTime(2026, 5, 5)), 1);
    expect(overdueCount([meeting], DateTime(2026, 5, 5), ownerId: 'a'), 0);
    expect(
      overdueCount([meeting.toggleAction('a', day)], DateTime(2026, 5, 5)),
      0,
    );
  });

  test('agenda progress counts finished topics', () {
    expect(meeting.agendaProgress, closeTo(1 / 3, 0.001));
    expect(meeting.toggleAgenda('2').toggleAgenda('3').agendaProgress, 1);
    expect(meeting.copyWith(agenda: []).agendaProgress, 0);
  });

  group('follow-ups', () {
    ActionItem due(int d, {bool urgent = false, DateTime? done}) => ActionItem(
      id: '$d$urgent',
      text: 't$d',
      ownerId: 'me',
      due: DateTime(2026, 5, d, 17),
      urgent: urgent,
      completedAt: done,
    );

    test('are grouped by urgency', () {
      expect(groupOf(due(3), day), FollowUpGroup.overdue);
      expect(groupOf(due(4), day), FollowUpGroup.today);
      expect(groupOf(due(11), day), FollowUpGroup.week);
      expect(groupOf(due(12), day), FollowUpGroup.later);
      expect(groupOf(due(3, done: day), day), FollowUpGroup.done);
    });

    test('urgent ones lead on the same day', () {
      final items = followUps([
        meeting.copyWith(actions: [due(5), due(5, urgent: true)]),
      ]);
      expect(items.first.action.urgent, isTrue);
    });

    test('punctuality compares days, not hours', () {
      final items = followUps([
        meeting.copyWith(
          actions: [
            due(4, done: DateTime(2026, 5, 4, 23)),
            due(3, done: DateTime(2026, 5, 4)),
          ],
        ),
      ]);
      expect(punctuality(items), 0.5);
      expect(punctuality([]), isNull);
    });
  });

  group('live session', () {
    test('books time per topic and moves to the next open one', () {
      final (started, session) = beginMeeting(meeting, day);
      expect(session.topicId, '2');
      expect(started.startedAt, day);
      final later = day.add(const Duration(minutes: 12));
      final (moved, next) = moveOn(started, session, later);
      expect(moved.agenda[1].secondsSpent, 720);
      expect(moved.agenda[1].done, isTrue);
      expect(next.topicId, '3');
      final ended = endMeeting(
        moved,
        next,
        later.add(const Duration(minutes: 3)),
      );
      expect(ended.agenda[2].secondsSpent, 180);
      expect(ended.agenda[2].done, isFalse);
      expect(ended.actualMinutes, 15);
    });

    test('jumping to a topic keeps the current one open', () {
      final (started, session) = beginMeeting(meeting, day);
      final (moved, next) = moveOn(
        started,
        session,
        day.add(const Duration(minutes: 1)),
        finish: false,
        topicId: '3',
      );
      expect(moved.agenda[1].done, isFalse);
      expect(moved.agenda[1].secondsSpent, 60);
      expect(next.topicId, '3');
    });

    test('closing afterwards uses the planned length', () {
      expect(closeAsPlanned(meeting).actualMinutes, meeting.minutes);
    });
  });

  group('scheduling', () {
    test('finds people booked twice, not back-to-back meetings', () {
      Meeting at(int minutesLater, List<String> people) => Meeting(
        id: '$minutesLater',
        title: 'o',
        start: day.add(Duration(minutes: minutesLater)),
        attendees: people,
      );
      final result = clashes(meeting, [
        meeting,
        at(30, ['a', 'b']),
        at(30, ['b']),
        at(45, ['a']),
      ]);
      expect(result.values.single, ['a']);
    });

    test('cadence avoids weekends', () {
      final saturday = DateTime(2026, 5, 2, 9);
      expect(Cadence.week.from(saturday), DateTime(2026, 5, 11, 9));
      expect(Cadence.fortnight.from(day), DateTime(2026, 5, 18, 10));
    });

    test('the next meeting carries over what is open', () {
      var id = 0;
      final next = planNext(meeting, start: day, newId: () => 'n${id++}');
      expect(next.agenda.map((a) => a.text), [
        'Review 1 open action',
        'y',
        'z',
        'later',
      ]);
      expect(next.agenda.every((a) => !a.done), isTrue);
      expect(next.series, meeting.id);
      expect(seriesOf(next, [next, meeting]), hasLength(2));
      expect(next.actions, isEmpty);
    });
  });

  test('minutes leave out empty sections', () {
    final text = writeMinutes(meeting, (id) => id == 'me' ? 'Alex' : 'Ada');
    expect(text, contains('Present: Alex, Ada'));
    expect(text, contains('- [ ] Do: Alex, due 4 May 2026'));
    expect(text, contains('- later (parked)'));
    expect(text, isNot(contains('NOTES')));
  });

  test('insights measure closed meetings of the period only', () {
    final closed = meeting.copyWith(
      startedAt: () => day,
      endedAt: () => day.add(const Duration(minutes: 60)),
      rating: 4,
    );
    final data = MeetingInsights(
      [closed, meeting],
      from: DateTime(2026, 5),
      to: DateTime(2026, 6),
      hourlyCost: 50,
    );
    expect(data.minutes, 60);
    expect(data.personMinutes, 120);
    expect(data.cost, 100);
    expect(data.onTime, 0);
    expect(data.withOutcome, 1);
    expect(data.averageRating, 4);
    expect(data.hoursByWeekday.first, 1);
  });

  test('inbox separates own and other actions', () {
    final now = DateTime(2026, 5, 6, 9);
    final tomorrow = Meeting(
      id: 't',
      title: 'Empty',
      start: DateTime(2026, 5, 7, 8),
      attendees: const ['me', 'a'],
      actions: [ActionItem(id: 'b', text: 'c', ownerId: 'a', due: day)],
    );
    final kinds = buildInbox([meeting, tomorrow], now: now).map((n) => n.kind);
    expect(kinds, [
      NoticeKind.close,
      NoticeKind.overdue,
      NoticeKind.noAgenda,
      NoticeKind.chase,
    ]);
    expect(
      buildInbox([tomorrow], now: now, agendaHours: 4).map((n) => n.kind),
      [NoticeKind.chase],
    );
  });

  test('meetings survive the JSON mapping', () {
    final full = meeting.toggleAction('a', day).copyWith(startedAt: () => day);
    expect(meetingFromJson(meetingToJson(full)), full);
  });
}

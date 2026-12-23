import 'package:volunteerly/domain/commitment.dart';
import 'package:volunteerly/domain/field.dart';
import 'package:volunteerly/domain/impact.dart';
import 'package:volunteerly/domain/matching.dart';
import 'package:volunteerly/domain/opportunity.dart';
import 'package:volunteerly/domain/people.dart';

import 'support/test_app.dart';

/// A Monday.
final now = DateTime(2026, 6, 15, 12);

Shift shift(
  String id,
  DateTime start, {
  double hours = 2,
  int capacity = 5,
  int taken = 0,
  int waiting = 0,
}) => Shift(
  id: id,
  start: start,
  hours: hours,
  capacity: capacity,
  taken: taken,
  waiting: waiting,
);

Commitment commitment(
  String id,
  DateTime start, {
  double hours = 2,
  CommitmentStatus status = CommitmentStatus.booked,
  String? shiftId = 's',
  Cause cause = Cause.nature,
  int position = 0,
  double impact = 0,
  bool late = false,
  DateTime? checkedIn,
  DateTime? submitted,
  String group = 'Group',
}) => Commitment(
  id: id,
  title: id,
  group: group,
  cause: cause,
  start: start,
  hours: hours,
  shiftId: shiftId,
  status: status,
  waitPosition: position,
  impact: impact,
  impactUnit: 'trees',
  isLateCancel: late,
  checkedInAt: checkedIn,
  submittedAt: submitted,
);

Commitment done(
  String id,
  DateTime start, {
  double hours = 2,
  Cause cause = Cause.nature,
}) => commitment(
  id,
  start,
  hours: hours,
  cause: cause,
  status: CommitmentStatus.submitted,
  submitted: start,
);

Opportunity opportunity({
  String id = 'o',
  Cause cause = Cause.nature,
  List<Skill> skills = const [],
  double km = 2,
  List<Shift>? shifts,
  String? host,
}) => Opportunity(
  id: id,
  title: 'Activity $id',
  cause: cause,
  about: '',
  place: 'Park',
  distanceKm: km,
  skills: skills,
  hostId: host,
  shifts: shifts ?? [shift('$id-a', DateTime(2026, 6, 20, 9))],
);

void main() {
  group('sign-up', () {
    final nine = DateTime(2026, 6, 20, 9);
    final booked = [commitment('b', nine, shiftId: 'x')];

    test('overlaps clash, back-to-back shifts do not', () {
      expect(
        signUpProblem(
          shift('n', nine.add(const Duration(hours: 1))),
          booked,
          now,
        ),
        contains('Clashes'),
      );
      expect(
        signUpProblem(
          shift('n', nine.add(const Duration(hours: 2))),
          booked,
          now,
        ),
        isNull,
      );
    });

    test('waiting and cancelled entries leave the calendar free', () {
      final items = [
        commitment('w', nine, shiftId: 'x', status: CommitmentStatus.waiting),
        commitment('c', nine, shiftId: 'y', status: CommitmentStatus.cancelled),
      ];
      expect(signUpProblem(shift('n', nine), items, now), isNull);
      expect(signUpProblem(shift('x', nine), items, now), contains('already'));
      expect(signUpProblem(shift('y', nine), items, now), isNull);
    });

    test('ten hours a day is the limit', () {
      final long = [commitment('b', nine, hours: 8, shiftId: 'x')];
      final evening = DateTime(2026, 6, 20, 18);
      expect(signUpProblem(shift('n', evening), long, now), isNull);
      expect(
        signUpProblem(shift('n', evening, hours: 2.5), long, now),
        isNotNull,
      );
    });

    test('started shifts are closed', () {
      expect(signUpProblem(shift('n', now), const [], now), isNotNull);
    });

    test('a waiting place opens once everyone ahead fits too', () {
      final waiting = commitment(
        'w',
        nine,
        status: CommitmentStatus.waiting,
        position: 2,
      );
      expect(canClaim(waiting, shift('s', nine, taken: 4), now), isFalse);
      expect(canClaim(waiting, shift('s', nine, taken: 3), now), isTrue);
      expect(canClaim(waiting, null, now), isFalse);
    });
  });

  group('on the day', () {
    test('check-in opens half an hour early and closes at the end', () {
      Commitment at(Duration offset) => commitment('c', now.add(offset));
      expect(checkInProblem(at(const Duration(minutes: 31)), now), isNotNull);
      expect(checkInProblem(at(const Duration(minutes: 30)), now), isNull);
      expect(checkInProblem(at(const Duration(minutes: -120)), now), isNull);
      expect(checkInProblem(at(const Duration(minutes: -121)), now), isNotNull);
    });

    test('hours are counted in quarters from the start', () {
      final early = commitment(
        'c',
        now,
        checkedIn: now.subtract(const Duration(minutes: 20)),
      );
      expect(workedHours(early, now.add(const Duration(minutes: 95))), 1.5);
      expect(workedHours(early, now.add(const Duration(minutes: 1))), 0.25);
      expect(workedHours(early, now.add(const Duration(hours: 9))), 4);
    });

    test('impact scales with the hours handed in', () {
      final result = submit(commitment('c', now, impact: 12), 3, now);
      expect(result.impact, 18);
      expect(result.isDone, isTrue);
    });

    test('hours count after the review period', () {
      final c = submit(commitment('c', now), 2, now);
      expect(c.isApproved(now.add(const Duration(hours: 47))), isFalse);
      expect(c.isApproved(now.add(const Duration(hours: 48))), isTrue);
    });

    test('cancelling is free until a day before', () {
      expect(
        isLateCancel(commitment('c', now.add(const Duration(hours: 24))), now),
        isFalse,
      );
      expect(
        isLateCancel(commitment('c', now.add(const Duration(hours: 23))), now),
        isTrue,
      );
    });

    test('reliability needs three shifts and ignores manual entries', () {
      final two = [done('a', now), done('b', now)];
      expect(reliability(two), isNull);
      final late = commitment(
        'l',
        now,
        status: CommitmentStatus.cancelled,
        late: true,
      );
      expect(reliability([...two, done('c', now), late]), 0.75);
      final manual = commitment(
        'm',
        now,
        shiftId: null,
        status: CommitmentStatus.submitted,
      );
      expect(reliability([...two, manual]), isNull);
    });
  });

  group('impact', () {
    test('only handed-in hours count', () {
      expect(totalHours([commitment('b', now), done('d', now)]), 2);
    });

    test('goal spreads the rest over the months left', () {
      final pace = goalPace([done('d', now, hours: 6)], 20, now);
      expect(pace.perMonth, 2);
      expect(goalPace([done('d', now, hours: 30)], 20, now).perMonth, 0);
    });

    test('month runs cross the new year', () {
      final items = [
        done('a', DateTime(2025, 11, 3)),
        done('b', DateTime(2025, 12, 3)),
        done('c', DateTime(2026, 1, 3)),
        done('d', DateTime(2026, 3, 3)),
      ];
      expect(longestMonthRun(items), 3);
    });

    test('certificate keeps reviewed group hours inside the period', () {
      final record = certificate(
        [
          done('a', DateTime(2026, 1, 1)),
          done('b', DateTime(2026, 3, 31, 23)),
          done('c', DateTime(2026, 4)),
          commitment(
            'm',
            DateTime(2026, 2),
            shiftId: null,
            status: CommitmentStatus.submitted,
          ),
        ],
        'Alex',
        DateTime(2026),
        DateTime(2026, 3, 31),
        now,
      );
      expect(record.total, 4);
      expect(record.lines.single.shifts, 2);
      expect(record.asText(), contains('Total: 4 hours'));
    });
  });

  group('matching', () {
    const profile = VolunteerProfile(
      skills: {Skill.outdoors},
      causes: {Cause.nature},
      slots: {(weekday: DateTime.saturday, part: DayPart.morning)},
      maxDistanceKm: 5,
    );

    test('a perfect fit scores 100', () {
      final match = matchFor(
        opportunity(skills: [Skill.outdoors]),
        profile,
        now,
      );
      expect(match.score, 100);
      expect(match.reasons, hasLength(4));
    });

    test('missing skills and distance cost points', () {
      final match = matchFor(
        opportunity(skills: [Skill.outdoors, Skill.driving], km: 9),
        profile,
        now,
      );
      expect(match.score, 35 + 13 + 25);
    });

    test('filters look at future shifts only', () {
      final past = opportunity(shifts: [shift('p', DateTime(2026, 6))]);
      expect(const OpportunityQuery().matches(past, 'G', now), isFalse);
      final full = opportunity(
        shifts: [shift('f', DateTime(2026, 6, 20, 9), taken: 5)],
      );
      expect(const OpportunityQuery().matches(full, 'G', now), isTrue);
      expect(
        const OpportunityQuery(openOnly: true).matches(full, 'G', now),
        isFalse,
      );
      expect(
        const OpportunityQuery(weekendOnly: true).matches(full, 'G', now),
        isTrue,
      );
    });
  });

  group('field', () {
    CrewUpdate update(String member, double hours, {int day = 10}) =>
        CrewUpdate(
          id: '$member$day',
          memberId: member,
          title: '',
          cause: Cause.food,
          hours: hours,
          at: DateTime(2026, 6, day),
        );
    const crew = Crew(
      id: 'c',
      name: 'Crew',
      motto: '',
      memberIds: ['a', 'b', 'x'],
      monthlyGoal: 10,
      joined: true,
    );
    final field = Field(
      meId: 'me',
      crews: [crew],
      commitments: [done('d', DateTime(2026, 6, 2), hours: 3)],
      updates: [update('a', 4), update('b', 2), update('x', 9)],
      bonds: [Bond(memberId: 'x', kind: BondKind.block, since: now)],
      opportunities: [
        opportunity(
          host: 'me',
          shifts: [shift('s1', DateTime(2026, 6, 14, 9))],
        ),
      ],
      signups: const [
        Signup(id: '1', opportunityId: 'o', shiftId: 's1', memberId: 'a'),
        Signup(
          id: '2',
          opportunityId: 'o',
          shiftId: 's1',
          memberId: 'b',
          attended: true,
        ),
      ],
    );

    test('standings include me and leave blocked members out', () {
      expect(field.standings(crew, now).map((s) => s.memberId), [
        'a',
        'me',
        'b',
      ]);
      expect(field.updatesOf(crew).map((u) => u.memberId), ['a', 'b']);
    });

    test('tasks come before news', () {
      final notices = buildNotices(field, now);
      expect(notices.first.kind, NoticeKind.attendance);
      expect(notices.first.text, startsWith('1 person'));
      expect(notices.skip(1).every((n) => !n.kind.isTask), isTrue);
    });
  });
}

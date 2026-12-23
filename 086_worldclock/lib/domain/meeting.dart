import 'package:worldclock/core/core.dart';

import 'city.dart';
import 'person.dart';

enum MeetingRepeat {
  none('Does not repeat', 0),
  weekly('Every week', 7),
  fortnightly('Every 2 weeks', 14);

  const MeetingRepeat(this.label, this.days);

  final String label;
  final int days;
}

class Meeting extends Entity {
  const Meeting({
    required this.id,
    required this.title,
    required this.startUtc,
    required this.durationMinutes,
    required this.anchorCityId,
    this.personIds = const [],
    this.repeat = MeetingRepeat.none,
    this.notes = '',
  });

  @override
  final String id;
  final String title;
  final DateTime startUtc;
  final int durationMinutes;

  /// A repeating meeting keeps its wall-clock time in this city, so everyone
  /// else sees it move when clocks change.
  final String anchorCityId;
  final List<String> personIds;
  final MeetingRepeat repeat;
  final String notes;

  Duration get duration => Duration(minutes: durationMinutes);

  /// Start of the first occurrence that has not ended at [after], or null when
  /// the meeting is over.
  DateTime? nextStart(City anchor, DateTime after) {
    if (startUtc.add(duration).isAfter(after)) return startUtc;
    if (repeat == MeetingRepeat.none) return null;
    final elapsed = after.difference(startUtc).inDays ~/ repeat.days;
    for (var n = elapsed; ; n++) {
      final start = occurrence(anchor, n);
      if (start.add(duration).isAfter(after)) return start;
    }
  }

  /// UTC start of occurrence [n], counting from zero.
  DateTime occurrence(City anchor, int n) {
    final wall = anchor.timeAt(startUtc);
    return anchor.toUtc(
      DateTime.utc(
        wall.year,
        wall.month,
        wall.day + n * repeat.days,
        wall.hour,
        wall.minute,
      ),
    );
  }

  List<DateTime> upcoming(City anchor, DateTime after, {int count = 6}) {
    final first = nextStart(anchor, after);
    if (first == null) return const [];
    if (repeat == MeetingRepeat.none) return [first];
    final index = (first.difference(startUtc).inHours / 24 / repeat.days)
        .round();
    return [for (var n = 0; n < count; n++) occurrence(anchor, index + n)];
  }

  @override
  List<Object?> get props => [
    id,
    title,
    startUtc,
    durationMinutes,
    anchorCityId,
    personIds,
    repeat,
    notes,
  ];
}

/// First upcoming occurrence whose local time in [city] differs from the one
/// before it.
DateTime? firstShift(Meeting meeting, City anchor, City city, DateTime after) {
  final starts = meeting.upcoming(anchor, after, count: 30);
  for (var i = 1; i < starts.length; i++) {
    final before = city.timeAt(starts[i - 1]);
    final now = city.timeAt(starts[i]);
    if (before.hour != now.hour || before.minute != now.minute) {
      return starts[i];
    }
  }
  return null;
}

/// Meetings from [others] whose next occurrence overlaps [start].
List<Meeting> conflictsWith({
  required DateTime start,
  required Duration duration,
  required Iterable<Meeting> others,
  required City Function(String id) cityOf,
}) => [
  for (final other in others)
    if (other.nextStart(cityOf(other.anchorCityId), start) case final begin?
        when begin.isBefore(start.add(duration)))
      other,
];

/// Someone who should attend, with the city they are in.
typedef Attendee = ({Person person, City city});

/// A candidate start time and how it treats every attendee.
class SlotScore {
  const SlotScore({required this.start, required this.fits});

  final DateTime start;

  /// Worst availability of each attendee during the meeting, in order.
  final List<Availability> fits;

  int get working => fits.where((f) => f == Availability.working).length;
  int get asleep => fits.where((f) => f == Availability.asleep).length;

  int get score => fits.fold(
    0,
    (sum, fit) =>
        sum +
        switch (fit) {
          Availability.working => 3,
          Availability.offHours => 1,
          Availability.dayOff => -2,
          Availability.asleep => -5,
        },
  );
}

SlotScore scoreSlot(List<Attendee> people, DateTime start, Duration duration) {
  final last = start.add(duration - const Duration(minutes: 1));
  Availability worst(Attendee a) {
    final first = a.person.availabilityAt(a.city, start);
    final end = a.person.availabilityAt(a.city, last);
    return first.index >= end.index ? first : end;
  }

  return SlotScore(start: start, fits: people.map(worst).toList());
}

/// Half-hour slots of [day] in [home], best first and then earliest first.
/// Slots before [notBefore] are left out.
List<SlotScore> rankSlots({
  required List<Attendee> people,
  required City home,
  required DateTime day,
  required Duration duration,
  DateTime? notBefore,
}) {
  if (people.isEmpty) return const [];
  final slots = <SlotScore>[];
  final seen = <DateTime>{};
  for (var half = 0; half < 48; half++) {
    final start = home.toUtc(
      DateTime.utc(day.year, day.month, day.day, half ~/ 2, half % 2 * 30),
    );
    if (notBefore != null && start.isBefore(notBefore)) continue;
    // A spring gap maps two wall times to one instant.
    if (seen.add(start)) slots.add(scoreSlot(people, start, duration));
  }
  return slots..sort((a, b) {
    final byScore = b.score.compareTo(a.score);
    return byScore != 0 ? byScore : a.start.compareTo(b.start);
  });
}

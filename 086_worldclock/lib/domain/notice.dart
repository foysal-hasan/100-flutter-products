import 'city.dart';
import 'clock_change.dart';
import 'meeting.dart';
import 'person.dart';

enum NoticeKind { clockChange, meetingSoon, meetingShift }

/// An inbox entry computed from the user's cities, team and meetings.
class Notice {
  const Notice({
    required this.id,
    required this.kind,
    required this.at,
    required this.title,
    required this.body,
    this.city,
    this.meeting,
  });

  final String id;
  final NoticeKind kind;

  /// When the thing it announces happens.
  final DateTime at;
  final String title;
  final String body;
  final City? city;
  final Meeting? meeting;
}

/// Everything worth knowing in the next [horizon], soonest first.
List<Notice> buildNotices({
  required DateTime now,
  required List<City> cities,
  required List<Person> people,
  required List<Meeting> meetings,
  required City home,
  required City Function(String id) cityOf,
  required String Function(DateTime wall) clock,
  Duration horizon = const Duration(days: 120),
}) {
  final notices = <Notice>[];
  final limit = now.add(horizon);
  final watched = {
    for (final city in cities) city.id: city,
    for (final p in people) p.cityId: cityOf(p.cityId),
  };
  for (final change in upcomingChanges(watched.values, now)) {
    if (change.at.isAfter(limit)) continue;
    final team = people.where((p) => p.cityId == change.city.id).length;
    notices.add(
      Notice(
        id: 'change-${change.city.id}-${change.at.toIso8601String()}',
        kind: NoticeKind.clockChange,
        at: change.at,
        title:
            '${change.city.name} clocks go ${change.isForward ? 'forward' : 'back'}',
        body:
            '${clock(change.wallBefore)} becomes ${clock(change.wallAfter)}'
            '${team == 0 ? '.' : ', affecting $team in your team.'}',
        city: change.city,
      ),
    );
  }
  for (final meeting in meetings) {
    final anchor = cityOf(meeting.anchorCityId);
    final next = meeting.nextStart(anchor, now);
    if (next == null) continue;
    if (next.difference(now) < const Duration(hours: 24)) {
      notices.add(
        Notice(
          id: 'soon-${meeting.id}-${next.toIso8601String()}',
          kind: NoticeKind.meetingSoon,
          at: next,
          title: meeting.title,
          body: next.isBefore(now)
              ? 'In progress now.'
              : 'Starts at ${clock(home.timeAt(next))} your time.',
          meeting: meeting,
        ),
      );
    }
    final shift = firstShift(meeting, anchor, home, now);
    if (shift != null && shift.isBefore(limit)) {
      notices.add(
        Notice(
          id: 'shift-${meeting.id}-${shift.toIso8601String()}',
          kind: NoticeKind.meetingShift,
          at: shift,
          title: '${meeting.title} moves',
          body:
              'It follows ${anchor.name}, so it starts at '
              '${clock(home.timeAt(shift))} your time from then on.',
          meeting: meeting,
        ),
      );
    }
  }
  return notices..sort((a, b) => a.at.compareTo(b.at));
}

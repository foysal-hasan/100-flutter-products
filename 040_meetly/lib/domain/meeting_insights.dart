import 'follow_ups.dart';
import 'meeting.dart';

/// How well meetings between two dates worked.
class MeetingInsights {
  MeetingInsights(
    Iterable<Meeting> all, {
    required DateTime from,
    required DateTime to,
    required this.hourlyCost,
  }) : meetings = all
           .where(
             (m) =>
                 m.isClosed && !m.start.isBefore(from) && m.start.isBefore(to),
           )
           .toList();

  /// Closed meetings of the period.
  final List<Meeting> meetings;

  /// Average cost of one person for one hour.
  final int hourlyCost;

  int get minutes => meetings.fold(0, (sum, m) => sum + m.actualMinutes);

  /// Working time of everyone involved, in minutes.
  int get personMinutes =>
      meetings.fold(0, (sum, m) => sum + m.actualMinutes * m.attendees.length);

  int get cost => (personMinutes * hourlyCost / 60).round();

  double _share(bool Function(Meeting m) test) =>
      meetings.isEmpty ? 0 : meetings.where(test).length / meetings.length;

  /// Meetings that ended with at least one decision or action.
  double get withOutcome =>
      _share((m) => m.decisions.isNotEmpty || m.actions.isNotEmpty);

  /// Up to five minutes over the plan still counts as on time.
  double get onTime => _share((m) => m.actualMinutes <= m.minutes + 5);

  double? get averageRating {
    final rated = meetings.where((m) => m.rating > 0);
    return rated.isEmpty
        ? null
        : rated.fold(0, (sum, m) => sum + m.rating) / rated.length;
  }

  double? get actionPunctuality => punctuality(followUps(meetings));

  /// Hours in meetings per weekday, Monday first.
  List<double> get hoursByWeekday => [
    for (var day = 1; day <= 7; day++)
      meetings
              .where((m) => m.start.weekday == day)
              .fold(0, (sum, m) => sum + m.actualMinutes) /
          60,
  ];

  /// Meetings with the most working time, highest first.
  List<Meeting> get mostExpensive => [...meetings]
    ..sort(
      (a, b) => (b.actualMinutes * b.attendees.length).compareTo(
        a.actualMinutes * a.attendees.length,
      ),
    );
}

/// Cost of [meeting] in whole currency units.
int meetingCost(Meeting meeting, int hourlyCost) =>
    (meeting.actualMinutes * meeting.attendees.length * hourlyCost / 60)
        .round();

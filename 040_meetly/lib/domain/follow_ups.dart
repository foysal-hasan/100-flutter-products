import 'package:meetly/core/core.dart' show DateOnly;

import 'meeting.dart';

/// An action with the meeting it came from.
typedef FollowUp = ({Meeting meeting, ActionItem action});

enum FollowUpGroup {
  overdue('Overdue'),
  today('Due today'),
  week('Next seven days'),
  later('Later'),
  done('Done');

  const FollowUpGroup(this.label);

  final String label;
}

/// Every action across meetings, earliest due first and urgent before others.
List<FollowUp> followUps(Iterable<Meeting> meetings) =>
    [
      for (final m in meetings)
        for (final a in m.actions) (meeting: m, action: a),
    ]..sort((a, b) {
      final byDay = a.action.due.dateOnly.compareTo(b.action.due.dateOnly);
      if (byDay != 0) return byDay;
      if (a.action.urgent != b.action.urgent) return a.action.urgent ? -1 : 1;
      return a.action.text.compareTo(b.action.text);
    });

int overdueCount(Iterable<Meeting> meetings, DateTime now, {String? ownerId}) =>
    followUps(meetings)
        .where(
          (f) =>
              f.action.isOverdue(now) &&
              (ownerId == null || f.action.ownerId == ownerId),
        )
        .length;

FollowUpGroup groupOf(ActionItem action, DateTime now) {
  if (action.done) return FollowUpGroup.done;
  if (action.isOverdue(now)) return FollowUpGroup.overdue;
  final due = action.due.dateOnly;
  if (due == now.dateOnly) return FollowUpGroup.today;
  return due.isAfter(DateTime(now.year, now.month, now.day + 7))
      ? FollowUpGroup.later
      : FollowUpGroup.week;
}

/// Follow-ups per group. Done ones are listed latest first.
Map<FollowUpGroup, List<FollowUp>> groupFollowUps(
  Iterable<FollowUp> items,
  DateTime now,
) {
  final groups = {for (final g in FollowUpGroup.values) g: <FollowUp>[]};
  for (final item in items) {
    groups[groupOf(item.action, now)]!.add(item);
  }
  groups[FollowUpGroup.done]!.sort(
    (a, b) => b.action.completedAt!.compareTo(a.action.completedAt!),
  );
  return groups;
}

/// Share of finished actions that were done by their due date, or null when
/// nothing is finished.
double? punctuality(Iterable<FollowUp> items) {
  final done = items.where((f) => f.action.done).toList();
  if (done.isEmpty) return null;
  return done.where((f) => !f.action.finishedLate).length / done.length;
}

import 'package:meetly/core/core.dart' show Equatable;

import 'follow_ups.dart';
import 'meeting.dart';
import 'person.dart';

enum NoticeKind {
  running('In progress'),
  close('To wrap up'),
  overdue('Your overdue actions'),
  dueToday('Due today'),
  noAgenda('Missing an agenda'),
  chase('Waiting for others');

  const NoticeKind(this.label);

  final String label;
}

class Notice extends Equatable {
  const Notice(this.kind, this.meeting, [this.action]);

  final NoticeKind kind;
  final Meeting meeting;
  final ActionItem? action;

  @override
  List<Object?> get props => [kind, meeting, action];
}

/// What needs the user's attention. Missing agendas are reported from
/// [agendaHours] before the start; actions of other people once they are
/// overdue.
List<Notice> buildInbox(
  List<Meeting> meetings, {
  required DateTime now,
  int agendaHours = 24,
}) {
  final byStart = [...meetings]..sort((a, b) => a.start.compareTo(b.start));
  final actions = followUps(meetings);
  bool mine(FollowUp f) => f.action.ownerId == myId;
  List<Notice> from(NoticeKind kind, bool Function(FollowUp f) test) => [
    for (final f in actions)
      if (test(f)) Notice(kind, f.meeting, f.action),
  ];
  return [
    for (final m in byStart)
      if (m.isRunning) Notice(NoticeKind.running, m),
    for (final m in byStart)
      if (!m.isRunning && m.needsClosing(now)) Notice(NoticeKind.close, m),
    ...from(NoticeKind.overdue, (f) => mine(f) && f.action.isOverdue(now)),
    ...from(
      NoticeKind.dueToday,
      (f) => mine(f) && groupOf(f.action, now) == FollowUpGroup.today,
    ),
    for (final m in byStart)
      if (m.agenda.isEmpty &&
          m.start.isAfter(now) &&
          m.start.difference(now).inHours < agendaHours)
        Notice(NoticeKind.noAgenda, m),
    ...from(NoticeKind.chase, (f) => !mine(f) && f.action.isOverdue(now)),
  ];
}

import 'package:pipeline_crm/core/core.dart';

import 'activity.dart';
import 'audit.dart';

class TimelineEvent {
  const TimelineEvent({
    required this.icon,
    required this.title,
    required this.at,
    this.body = '',
    this.isNote = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final DateTime at;
  final bool isNote;
}

/// Notes, finished activities and changes of one deal, newest first. Activity
/// audit lines are skipped because the activity itself is shown.
List<TimelineEvent> dealTimeline(
  String dealId, {
  required Iterable<Note> notes,
  required Iterable<Activity> activities,
  required Iterable<AuditEntry> audit,
}) => [
  for (final n in notes)
    if (n.dealId == dealId)
      TimelineEvent(
        icon: Icons.sticky_note_2_outlined,
        title: n.author,
        body: n.text,
        at: n.at,
        isNote: true,
      ),
  for (final a in activities)
    if (a.dealId == dealId && a.done)
      TimelineEvent(
        icon: a.type.icon,
        title: a.subject,
        body: a.outcome,
        at: a.completedAt!,
      ),
  for (final e in audit)
    if (e.dealId == dealId && e.kind != AuditKind.activity)
      TimelineEvent(
        icon: e.kind.icon,
        title: e.summary,
        body: e.actor,
        at: e.at,
      ),
]..sort((a, b) => b.at.compareTo(a.at));

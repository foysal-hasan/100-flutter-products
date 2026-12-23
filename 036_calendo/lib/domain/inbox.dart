import 'package:calendo/core/core.dart' show Equatable;

import 'event.dart';
import 'timeline.dart';

enum NoticeKind {
  invitation('Invitations'),
  reminder('Reminders'),
  conflict('Conflicts'),
  awaiting('Waiting for replies');

  const NoticeKind(this.label);

  final String label;
}

/// Something that needs attention. [id] is stable, so a dismissal sticks.
class Notice extends Equatable {
  const Notice(this.kind, this.event, {this.other, this.pending = 0});

  final NoticeKind kind;
  final CalendarEvent event;

  /// The clashing event of a conflict.
  final CalendarEvent? other;

  /// Guests who have not replied.
  final int pending;

  String get id => [
    kind.name,
    event.id,
    event.start.toIso8601String(),
    ?other?.id,
  ].join('|');

  @override
  List<Object?> get props => [kind, event, other, pending];
}

/// Derives notices from upcoming [occurrences]. An invitation to a series is
/// shown once. Each clashing pair is reported once.
List<Notice> buildInbox(
  List<CalendarEvent> occurrences, {
  required DateTime now,
  Set<String> dismissed = const {},
}) {
  final upcoming = occurrences.where((e) => e.end.isAfter(now)).toList()
    ..sort((a, b) => a.start.compareTo(b.start));
  final invited = <String>{};
  final notices = <Notice>[];
  for (final (i, e) in upcoming.indexed) {
    if (e.isInvitation && e.response == Rsvp.pending) {
      if (invited.add(e.id)) notices.add(Notice(NoticeKind.invitation, e));
      continue;
    }
    if (e.response == Rsvp.declined) continue;
    if (e.start.isAfter(now) &&
        e.reminders.any(
          (m) => !e.start.subtract(Duration(minutes: m)).isAfter(now),
        )) {
      notices.add(Notice(NoticeKind.reminder, e));
    }
    for (final other in conflictsFor(e, upcoming.sublist(i + 1))) {
      if (other.response != Rsvp.pending) {
        notices.add(Notice(NoticeKind.conflict, e, other: other));
      }
    }
    final pending = e.guests.values.where((r) => r == Rsvp.pending).length;
    if (pending > 0 && e.start.difference(now) < const Duration(days: 3)) {
      notices.add(Notice(NoticeKind.awaiting, e, pending: pending));
    }
  }
  return notices.where((n) => !dismissed.contains(n.id)).toList()..sort((a, b) {
    final byKind = a.kind.index.compareTo(b.kind.index);
    return byKind != 0 ? byKind : a.event.start.compareTo(b.event.start);
  });
}

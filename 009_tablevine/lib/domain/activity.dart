import 'package:tablevine/core/core.dart' show Equatable;

import 'booking.dart';
import 'table_alert.dart';
import 'venue.dart';
import 'visit.dart';

enum ActivityKind { reminder, deadline, alert, diary }

/// An inbox entry computed from bookings, alerts and the diary.
class Activity extends Equatable {
  const Activity({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.at,
    required this.targetId,
  });

  final String id;
  final ActivityKind kind;
  final String title;
  final String body;

  /// Sort key; the most urgent entries come first.
  final DateTime at;

  /// Booking or alert id.
  final String targetId;

  @override
  List<Object?> get props => [id, kind, title, body, at, targetId];
}

List<Activity> buildActivity({
  required List<Booking> bookings,
  required List<TableAlert> alerts,
  required List<Venue> venues,
  required List<Visit> visits,
  required Duration reminderLead,
  required DateTime now,
}) {
  final byId = {for (final v in venues) v.id: v};
  const deadlineNotice = Duration(hours: 24);
  return [
    for (final a in alerts)
      if (byId[a.venueId] case final venue? when !a.isExpiredAt(now))
        if (a.matches(venue, bookings, now) case [final first, ...])
          Activity(
            id: 'alert-${a.id}-${first.time.toIso8601String()}',
            kind: ActivityKind.alert,
            title: 'A table opened at ${venue.name}',
            body: 'For ${a.party}. Take it before somebody else does.',
            at: now,
            targetId: a.id,
          ),
    for (final b in bookings)
      if (b.isUpcoming(now)) ...[
        if (b.at.difference(now) <= reminderLead)
          Activity(
            id: 'soon-${b.id}',
            kind: ActivityKind.reminder,
            title: 'See you soon at ${b.venueName}',
            body: 'Table for ${b.party}, ${b.area.toLowerCase()}.',
            at: b.at.subtract(reminderLead),
            targetId: b.id,
          ),
        if (b.freeCancelHours > 0 &&
            now.isBefore(b.freeUntil) &&
            b.freeUntil.difference(now) <= deadlineNotice)
          Activity(
            id: 'deadline-${b.id}',
            kind: ActivityKind.deadline,
            title: 'Last day to change your mind',
            body: '${b.venueName} can be cancelled for free until tomorrow.',
            at: b.freeUntil.subtract(deadlineNotice),
            targetId: b.id,
          ),
      ],
    for (final b in unwrittenVisits(bookings, visits, now))
      Activity(
        id: 'diary-${b.id}',
        kind: ActivityKind.diary,
        title: 'How was ${b.venueName}?',
        body: 'Add it to your diary while you remember the dessert.',
        at: b.endsAt,
        targetId: b.id,
      ),
  ]..sort((a, b) => b.at.compareTo(a.at));
}

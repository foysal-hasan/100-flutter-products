import 'package:salonly/core/core.dart';

import 'catalogue.dart';
import 'slots.dart';
import 'visit.dart';

enum NoticeKind {
  reminder(Icons.event_available_outlined),
  spot(Icons.notifications_active_outlined),
  review(Icons.star_outline_rounded),
  changed(Icons.edit_calendar_outlined);

  const NoticeKind(this.icon);

  final IconData icon;
}

class Notice extends Equatable {
  const Notice({
    required this.kind,
    required this.id,
    required this.title,
    required this.body,
    required this.at,
    this.visitId = '',
    this.waitlist,
  });

  final NoticeKind kind;
  final String id;
  final String title;
  final String body;
  final DateTime at;
  final String visitId;
  final WaitlistEntry? waitlist;

  @override
  List<Object?> get props => [kind, id];
}

/// Whether [entry] can now be booked.
bool waitlistHasSpot(
  WaitlistEntry entry, {
  required List<SalonService> services,
  required List<Artist> artists,
  required List<Visit> visits,
  required List<TimeBlock> blocks,
  required DateTime now,
}) {
  final service = services.where((s) => s.id == entry.serviceId).firstOrNull;
  if (service == null) return false;
  return anyArtistSlots(
    artists: artists
        .where(
          (a) =>
              a.categories.contains(service.category) &&
              (entry.artistId.isEmpty || a.id == entry.artistId),
        )
        .toList(),
    day: entry.day,
    minutes: service.minutes,
    visits: visits,
    blocks: blocks,
    now: now,
  ).isNotEmpty;
}

/// Reminders, open waitlist spots, changes made by the salon and visits still
/// to be reviewed, most recent first.
List<Notice> guestNotices({
  required List<Visit> mine,
  required List<Review> reviews,
  required List<WaitlistEntry> openSpots,
  required String Function(String serviceId) serviceName,
  required String Function(String artistId) artistName,
  required int reminderHours,
  required DateTime now,
}) {
  final reviewed = {for (final r in reviews) r.visitId};
  return [
    for (final v in mine) ...[
      if (v.status == VisitStatus.booked &&
          v.start.isAfter(now) &&
          v.start.difference(now).inHours < reminderHours)
        Notice(
          kind: NoticeKind.reminder,
          id: 'reminder-${v.id}-${v.start.toIso8601String()}',
          title: '${v.title} is coming up',
          body:
              '${Fmt.weekday(v.start)} at ${Fmt.time(v.start)} with '
              '${artistName(v.artistId)}',
          at: v.start.subtract(Duration(hours: reminderHours)),
          visitId: v.id,
        ),
      for (final e in v.events.where((e) => e.byStaff))
        if (v.isActive || v.status == VisitStatus.cancelled)
          Notice(
            kind: NoticeKind.changed,
            id: 'change-${v.id}-${e.at.toIso8601String()}',
            title: 'The salon updated your visit',
            body: '${v.title}: ${e.text}',
            at: e.at,
            visitId: v.id,
          ),
      if (v.status == VisitStatus.completed &&
          !reviewed.contains(v.id) &&
          now.difference(v.end).inDays < 30)
        Notice(
          kind: NoticeKind.review,
          id: 'review-${v.id}',
          title: 'How was your ${v.title.toLowerCase()}?',
          body: 'Leave a review for ${artistName(v.artistId)}',
          at: v.end,
          visitId: v.id,
        ),
    ],
    for (final w in openSpots)
      Notice(
        kind: NoticeKind.spot,
        id: 'spot-${w.id}',
        title: 'A time opened up',
        body: '${serviceName(w.serviceId)} on ${Fmt.weekday(w.day)}',
        at: now,
        waitlist: w,
      ),
  ]..sort((a, b) => b.at.compareTo(a.at));
}

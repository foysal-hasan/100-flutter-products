import 'package:meetcircle/core/core.dart';

import 'circle.dart';
import 'meetup.dart';
import 'member.dart';

enum NoticeKind {
  reminder,
  promoted,
  announcement,
  changed,
  cancelled,
  review,
  answer,
  question,
  joinRequest,
}

class Notice extends Equatable {
  const Notice({
    required this.kind,
    required this.at,
    this.event,
    this.circle,
    this.actorId,
    this.text = '',
  });

  final NoticeKind kind;
  final DateTime at;
  final Meetup? event;
  final Circle? circle;
  final String? actorId;
  final String text;

  @override
  List<Object?> get props => [kind, at, event?.id, circle?.id, actorId, text];
}

/// Everything the signed-in user should know, newest first. [reminderLead] is
/// how long before the start a reminder appears.
List<Notice> buildInbox({
  required Iterable<Meetup> events,
  required Iterable<Circle> circles,
  required DateTime now,
  required Duration reminderLead,
  required bool Function(String id) isBlocked,
}) {
  final notices = <Notice>[];
  for (final e in events) {
    final mine = e.mine;
    if (mine != null && !e.isHosting) {
      if (e.cancelReason case final reason?) {
        notices.add(
          Notice(
            kind: NoticeKind.cancelled,
            at: e.changedAt ?? e.startsAt,
            event: e,
            text: reason,
          ),
        );
        continue;
      }
      final remindAt = e.startsAt.subtract(reminderLead);
      if (mine.status == RsvpStatus.going &&
          !now.isBefore(remindAt) &&
          now.isBefore(e.startsAt)) {
        notices.add(Notice(kind: NoticeKind.reminder, at: remindAt, event: e));
      }
      if (mine.promotedAt case final at?) {
        notices.add(Notice(kind: NoticeKind.promoted, at: at, event: e));
      }
      if (e.changedAt case final at? when at.isAfter(mine.at)) {
        notices.add(Notice(kind: NoticeKind.changed, at: at, event: e));
      }
      if (e.canReview(me, now)) {
        notices.add(Notice(kind: NoticeKind.review, at: e.endsAt, event: e));
      }
      for (final post in e.posts) {
        if (post.isAnnouncement && !isBlocked(post.authorId)) {
          notices.add(
            Notice(
              kind: NoticeKind.announcement,
              at: post.at,
              event: e,
              actorId: post.authorId,
              text: post.text,
            ),
          );
        }
      }
    }
    if (e.isHosting) {
      for (final r in e.rsvps) {
        if (r.memberId == me || isBlocked(r.memberId)) continue;
        notices.add(
          Notice(
            kind: NoticeKind.answer,
            at: r.at,
            event: e,
            actorId: r.memberId,
            text: r.status.name,
          ),
        );
      }
      for (final post in e.posts) {
        if (post.authorId == me || isBlocked(post.authorId)) continue;
        notices.add(
          Notice(
            kind: NoticeKind.question,
            at: post.at,
            event: e,
            actorId: post.authorId,
            text: post.text,
          ),
        );
      }
    }
  }
  for (final c in circles.where((c) => c.isOrganizer)) {
    for (final r in c.requests.where((r) => !isBlocked(r.memberId))) {
      notices.add(
        Notice(
          kind: NoticeKind.joinRequest,
          at: r.at,
          circle: c,
          actorId: r.memberId,
          text: r.note,
        ),
      );
    }
  }
  return notices..sort((a, b) => b.at.compareTo(a.at));
}

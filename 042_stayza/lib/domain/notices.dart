import 'package:stayza/core/core.dart';

import 'booking.dart';
import 'conversation.dart';
import 'listing.dart';
import 'review.dart';

enum NoticeKind { arrival, access, balance, refund, review, message }

class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.listingId,
    this.bookingId,
  });

  final String id;
  final NoticeKind kind;
  final String title;
  final String body;
  final String listingId;
  final String? bookingId;

  @override
  List<Object?> get props => [id, kind, title, body, listingId, bookingId];
}

/// What needs the guest's attention, ordered by [NoticeKind] importance.
List<Notice> noticesFor({
  required List<Booking> bookings,
  required List<Listing> listings,
  required List<Conversation> conversations,
  required List<Review> reviews,
  required DateTime now,
}) {
  final homes = {for (final l in listings) l.id: l};
  final notices = <Notice>[];
  void add(NoticeKind kind, Booking b, String title, String body) =>
      notices.add(
        Notice(
          id: '${kind.name}-${b.id}',
          kind: kind,
          title: title,
          body: body,
          listingId: b.listingId,
          bookingId: b.id,
        ),
      );

  for (final b in bookings) {
    final home = homes[b.listingId];
    if (home == null || b.isCancelled) continue;
    final wait = DateSpan(now, b.checkIn).nights;
    if (b.phase(now) == StayPhase.upcoming) {
      if (b.showsAccess(now)) {
        add(
          NoticeKind.access,
          b,
          'Your door code is ready',
          'Arrival details for ${home.title} are in your trip.',
        );
      } else if (wait <= 30) {
        add(
          NoticeKind.arrival,
          b,
          '${home.city} in $wait days',
          '${home.title}, from ${Fmt.weekday(b.checkIn)}.',
        );
      }
      if (b.dueCents > 0) {
        add(
          NoticeKind.balance,
          b,
          'Balance due ${Fmt.dayMonth(b.balanceDue)}',
          '${Fmt.money(b.dueCents / 100)} is open for ${home.title}.',
        );
      }
      final deadline = home.policy.fullRefundUntil(
        checkIn: b.checkIn,
        bookedAt: b.bookedAt ?? b.checkIn,
      );
      final left = deadline.difference(now);
      if (!left.isNegative && left.inDays < 5) {
        add(
          NoticeKind.refund,
          b,
          'Full refund ends soon',
          'Cancel ${home.title} by ${Fmt.weekday(deadline)} at no cost.',
        );
      }
    }
    if (b.canReview(now) && reviews.every((r) => r.bookingId != b.id)) {
      final days = b.checkOut.add(const Duration(days: 14)).difference(now);
      add(
        NoticeKind.review,
        b,
        'How was ${home.city}?',
        'You have ${days.inDays + 1} days left to review ${home.title}.',
      );
    }
  }
  for (final c in conversations.where((c) => c.unread > 0)) {
    final home = homes[c.listingId];
    if (home == null) continue;
    notices.add(
      Notice(
        id: 'message-${c.last?.id}',
        kind: NoticeKind.message,
        title: '${home.host.split(' ').first} wrote to you',
        body: c.last?.text ?? '',
        listingId: c.listingId,
      ),
    );
  }
  return notices..sort((a, b) => a.kind.index.compareTo(b.kind.index));
}

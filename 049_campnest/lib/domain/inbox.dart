import 'package:campnest/core/core.dart';

import 'booking.dart';
import 'packing.dart';
import 'site.dart';
import 'stay.dart';

enum InboxKind { arrival, packing, deadline, review, refund }

class InboxItem extends Equatable {
  const InboxItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.bookingId,
  });

  final String id;
  final InboxKind kind;
  final String title;
  final String body;
  final String bookingId;

  @override
  List<Object?> get props => [id, kind, title, body, bookingId];
}

/// Derives notifications from bookings, packing lists and reviews.
List<InboxItem> buildInbox({
  required Iterable<Booking> bookings,
  required Iterable<Campsite> sites,
  required Iterable<GearItem> gear,
  required Iterable<SiteReview> reviews,
  required DateTime now,
}) {
  final byId = {for (final s in sites) s.id: s};
  final sorted = [...bookings]
    ..sort((a, b) => a.daysUntil(now).abs().compareTo(b.daysUntil(now).abs()));
  final items = <InboxItem>[];
  void add(InboxKind kind, Booking b, String title, String body) => items.add(
    InboxItem(
      id: '${kind.name}-${b.id}-${b.dates.start.toIso8601String()}',
      kind: kind,
      title: title,
      body: body,
      bookingId: b.id,
    ),
  );
  for (final b in sorted) {
    final days = b.daysUntil(now);
    final site = byId[b.siteId];
    switch (b.phase(now)) {
      case BookingPhase.upcoming || BookingPhase.staying:
        if (b.codeVisible(now)) {
          add(
            InboxKind.arrival,
            b,
            'Your gate code for ${b.siteName}',
            'Code ${b.code}, plot ${b.plot.number}. Check-in opens at 14:00.',
          );
        }
        final open = gear.where((g) => g.bookingId == b.id && !g.packed).length;
        if (open > 0 && days >= 0 && days <= 7) {
          add(
            InboxKind.packing,
            b,
            '$open things left to pack',
            '${b.siteName} starts ${days == 0 ? 'today' : 'in $days days'}.',
          );
        }
        final free = days - (site?.policy.fullDays ?? 0);
        if (site != null && free >= 0 && free <= 5) {
          add(
            InboxKind.deadline,
            b,
            'Free cancellation ends ${free == 0
                ? 'today'
                : free == 1
                ? 'tomorrow'
                : 'in $free days'}',
            '${b.siteName}, ${cents(b.paidCents)}.',
          );
        }
      case BookingPhase.past:
        final since = now.dateOnly.difference(b.dates.end).inDays;
        if (since <= 60 && reviews.every((r) => r.bookingId != b.id)) {
          add(
            InboxKind.review,
            b,
            'How was ${b.siteName}?',
            'Share a few words for the next campers.',
          );
        }
      case BookingPhase.cancelled:
        if (b.refundCents > 0) {
          add(
            InboxKind.refund,
            b,
            'Refund of ${cents(b.refundCents)} issued',
            'For your cancelled stay at ${b.siteName}.',
          );
        }
    }
  }
  return items;
}

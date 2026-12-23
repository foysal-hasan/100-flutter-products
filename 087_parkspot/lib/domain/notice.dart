import 'package:parkspot/core/core.dart';

import 'booking.dart';
import 'lot.dart';
import 'pricing.dart';
import 'session.dart';
import 'wallet.dart';

enum NoticeKind { overdue, session, booking, pass, card, balance }

/// An inbox entry computed from sessions, bookings and payments.
class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.at,
    this.booking,
  });

  final String id;
  final NoticeKind kind;
  final String title;
  final String body;
  final DateTime at;
  final Booking? booking;

  bool get isUrgent => kind == NoticeKind.overdue;

  @override
  List<Object?> get props => [id, kind, title, body, at, booking];
}

/// Below this the wallet asks for a top-up.
const lowBalanceCents = 500;

/// Urgent entries first, then soonest first.
List<Notice> buildNotices({
  required DateTime now,
  required Iterable<ParkingSession> sessions,
  required Iterable<Booking> bookings,
  required Iterable<ParkingPass> passes,
  required Iterable<PaymentCard> cards,
  required int balanceCents,
  required Duration remindBefore,
}) {
  final notices = <Notice>[
    for (final s in sessions.where((s) => s.isActive))
      if (s.plannedEnd case final end?)
        if (!now.isBefore(end.subtract(remindBefore)))
          Notice(
            id: 'session-${s.id}-${end.toIso8601String()}',
            kind: s.isOverdueAt(now) ? NoticeKind.overdue : NoticeKind.session,
            title: s.isOverdueAt(now)
                ? '${s.plate} is past its planned time'
                : '${s.plate} is due back soon',
            body:
                '${s.lotName}, bay ${ParkingLot.bayLabel(s.bay)}. '
                'Planned until ${Fmt.time(end)}.',
            at: end,
          ),
    for (final b in bookings)
      if (b.isUpcomingAt(now) &&
          b.start.difference(now) <= const Duration(hours: 24))
        Notice(
          id: 'booking-${b.id}',
          kind: NoticeKind.booking,
          title: b.canCheckInAt(now)
              ? 'You can check in at ${b.lotName}'
              : 'Booking at ${b.lotName}',
          body:
              'Bay ${ParkingLot.bayLabel(b.bay)}, '
              '${Fmt.weekday(b.start)} at ${Fmt.time(b.start)}.',
          at: b.start,
          booking: b,
        ),
    for (final p in passes)
      if (p.isActiveAt(now) &&
          p.until.difference(now) <= const Duration(days: 7))
        Notice(
          id: 'pass-${p.id}',
          kind: NoticeKind.pass,
          title: '${p.lotName} pass ends soon',
          body: 'It covers ${p.plate} until ${Fmt.date(p.until)}.',
          at: p.until,
        ),
    for (final c in cards)
      if (c.isExpiredAt(now.add(const Duration(days: 45))))
        Notice(
          id: 'card-${c.id}-${c.expiry}',
          kind: NoticeKind.card,
          title: c.isExpiredAt(now)
              ? '${c.label} has expired'
              : '${c.label} expires soon',
          body: 'Add a new card to keep paying without interruption.',
          at: DateTime(c.expiryYear, c.expiryMonth + 1),
        ),
    if (balanceCents < lowBalanceCents)
      Notice(
        id: 'balance-$balanceCents',
        kind: NoticeKind.balance,
        title: 'Wallet is running low',
        body: '${money(balanceCents)} left. Top up to pay faster.',
        at: now,
      ),
  ];
  return notices..sort((a, b) {
    if (a.isUrgent != b.isUrgent) return a.isUrgent ? -1 : 1;
    return a.at.compareTo(b.at);
  });
}

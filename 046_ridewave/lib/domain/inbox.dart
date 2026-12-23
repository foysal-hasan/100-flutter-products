import 'package:ridewave/core/core.dart';

import 'pricing.dart';
import 'reservation.dart';
import 'ride.dart';
import 'support.dart';
import 'wallet.dart';

enum InboxKind { upcoming, rate, promo, support, payment, budget }

class InboxItem extends Equatable {
  const InboxItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.at,
    this.targetId = '',
  });

  final String id;
  final InboxKind kind;
  final String title;
  final String body;
  final DateTime at;

  /// The ride, reservation or ticket this item opens.
  final String targetId;

  @override
  List<Object?> get props => [id, kind, title, body, at, targetId];
}

/// Derives notifications from the rider's data, newest first.
List<InboxItem> buildInbox({
  required Iterable<Ride> rides,
  required Iterable<Reservation> reservations,
  required Iterable<Promo> promos,
  required Iterable<Ticket> tickets,
  required Iterable<PaymentMethod> methods,
  required int budgetCents,
  required DateTime now,
}) {
  final spent = monthlySpend(rides, now);
  return [
    for (final r in reservations)
      if (r.at.isAfter(now) && r.at.difference(now) < const Duration(days: 2))
        InboxItem(
          id: 'up-${r.id}-${r.at.toIso8601String()}',
          kind: InboxKind.upcoming,
          title: 'Upcoming ride to ${r.destination.name}',
          body:
              '${Fmt.weekday(r.at)} at ${Fmt.time(r.at)} from ${r.pickup.name}',
          at: now,
          targetId: r.id,
        ),
    for (final r in rides)
      if (r.needsRating && r.canRate(now))
        InboxItem(
          id: 'rate-${r.id}',
          kind: InboxKind.rate,
          title: 'How was your trip to ${r.destination.name}?',
          body: 'Rate your driver and add a tip.',
          at: r.date,
          targetId: r.id,
        ),
    for (final t in tickets)
      if (!t.resolved && t.hasReply)
        InboxItem(
          id: 'ticket-${t.id}-${t.messages.length}',
          kind: InboxKind.support,
          title: 'Support replied',
          body: t.messages.last.text,
          at: t.updated,
          targetId: t.id,
        ),
    for (final p in promos)
      if (p.isActive(now) && p.expires.difference(now).inDays < 7)
        InboxItem(
          id: 'promo-${p.id}',
          kind: InboxKind.promo,
          title: '${p.code} ends ${Fmt.dayMonth(p.expires)}',
          body: '${p.percentOff}% off, up to ${cents(p.capCents)} per ride.',
          at: p.expires.subtract(const Duration(days: 7)),
        ),
    for (final m in methods)
      if (m.kind == PaymentKind.card &&
          !m.isExpired(now) &&
          DateTime(m.expiryYear, m.expiryMonth + 1).difference(now).inDays < 45)
        InboxItem(
          id: 'card-${m.id}',
          kind: InboxKind.payment,
          title: '${m.brand} ending ${m.last4} expires soon',
          body: 'Add a new card to avoid failed payments.',
          at: DateTime(now.year, now.month),
        ),
    if (budgetCents > 0 && spent >= budgetCents * 0.8)
      InboxItem(
        id: 'budget-${now.year}-${now.month}-${spent >= budgetCents}',
        kind: InboxKind.budget,
        title: spent >= budgetCents
            ? 'You passed your ride budget'
            : 'You used ${Fmt.percent(spent / budgetCents)} of your budget',
        body: '${cents(spent)} of ${cents(budgetCents)} this month.',
        at: now.dateOnly,
      ),
  ]..sort((a, b) => b.at.compareTo(a.at));
}

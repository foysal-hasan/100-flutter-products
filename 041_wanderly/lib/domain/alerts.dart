import 'package:wanderly/core/core.dart';

import 'booking.dart';
import 'expense.dart';
import 'trip.dart';

enum AlertKind { departure, refund, payment, budget, clash, passport, settle }

/// Something about a trip that needs attention.
class Alert extends Equatable {
  const Alert({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.tripId,
    required this.urgency,
    this.bookingId,
  });

  /// Stable while the situation is unchanged, so it can be marked as read.
  final String id;
  final AlertKind kind;
  final String title;
  final String body;
  final String tripId;
  final String? bookingId;

  /// Days left to act; lower comes first.
  final int urgency;

  @override
  List<Object?> get props => [id, kind, title, body, tripId, bookingId];
}

/// Many countries require a passport valid for six months after the visit.
bool passportTooShort(DateTime expiry, DateTime tripEnd) =>
    expiry.isBefore(DateTime(tripEnd.year, tripEnd.month + 6, tripEnd.day));

/// Alerts for all trips, most urgent first.
List<Alert> alertsFor({
  required List<Trip> trips,
  required List<Booking> bookings,
  required List<Expense> expenses,
  required DateTime now,
  int reminderDays = 14,
  DateTime? passportExpiry,
}) {
  final alerts = <Alert>[];
  for (final trip in trips) {
    final ledger = Ledger.of(trip, expenses);
    final phase = trip.phase(now);
    final wait = trip.daysUntil(now);
    if (phase == TripPhase.past) {
      final owed = ledger.settlements.length;
      if (owed > 0) {
        alerts.add(
          Alert(
            id: 'settle-${trip.id}-$owed',
            kind: AlertKind.settle,
            title: 'Settle up for ${trip.title}',
            body: owed == 1
                ? 'One repayment is still open.'
                : '$owed repayments are still open.',
            tripId: trip.id,
            urgency: 60,
          ),
        );
      }
      continue;
    }
    if (phase == TripPhase.upcoming && wait <= reminderDays) {
      final left = trip.packing.length - trip.packedCount;
      alerts.add(
        Alert(
          id: 'departure-${trip.id}-$wait',
          kind: AlertKind.departure,
          title: wait == 1
              ? '${trip.title} starts tomorrow'
              : '${trip.title} in $wait days',
          body: left == 0
              ? 'Everything on your list is packed.'
              : '$left ${left == 1 ? 'item' : 'items'} left to pack.',
          tripId: trip.id,
          urgency: wait,
        ),
      );
    }
    if (passportExpiry != null && passportTooShort(passportExpiry, trip.end)) {
      alerts.add(
        Alert(
          id: 'passport-${trip.id}',
          kind: AlertKind.passport,
          title: 'Check your passport for ${trip.country}',
          body:
              'It expires ${Fmt.date(passportExpiry)}, less than six months '
              'after you return.',
          tripId: trip.id,
          urgency: wait < 0 ? 0 : wait ~/ 2,
        ),
      );
    }
    final clashes = trip.clashingIds.length;
    if (clashes > 0) {
      alerts.add(
        Alert(
          id: 'clash-${trip.id}-$clashes',
          kind: AlertKind.clash,
          title: 'Overlapping plans',
          body: '$clashes activities in ${trip.title} share a time slot.',
          tripId: trip.id,
          urgency: wait < 0 ? 0 : wait,
        ),
      );
    }
    if (ledger.used >= 0.8) {
      final over = ledger.leftCents < 0;
      alerts.add(
        Alert(
          id: 'budget-${trip.id}-${over ? 'over' : 'near'}',
          kind: AlertKind.budget,
          title: over ? 'Over budget' : 'Budget nearly used',
          body:
              '${Fmt.percent(ledger.used)} of the ${trip.title} budget is '
              'spent.',
          tripId: trip.id,
          urgency: over ? 1 : 10,
        ),
      );
    }
    for (final b in bookings.where((b) => b.tripId == trip.id)) {
      if (b.cancelled || b.end.isBefore(now)) continue;
      final refundDays = b.cancelBy?.difference(now).inDays;
      if (b.isRefundable(now) && refundDays! <= 5) {
        alerts.add(
          Alert(
            id: 'refund-${b.id}',
            kind: AlertKind.refund,
            title: 'Free cancellation ends soon',
            body: '${b.title}: until ${Fmt.weekday(b.cancelBy!)}.',
            tripId: trip.id,
            bookingId: b.id,
            urgency: refundDays,
          ),
        );
      }
      final startsIn = b.start.difference(now).inDays;
      if (!b.paid && startsIn <= reminderDays) {
        alerts.add(
          Alert(
            id: 'payment-${b.id}',
            kind: AlertKind.payment,
            title: 'Payment due',
            body: '${b.title}, ${Fmt.weekday(b.start)}, is not paid yet.',
            tripId: trip.id,
            bookingId: b.id,
            urgency: startsIn < 0 ? 0 : startsIn,
          ),
        );
      }
    }
  }
  return alerts..sort((a, b) => a.urgency.compareTo(b.urgency));
}

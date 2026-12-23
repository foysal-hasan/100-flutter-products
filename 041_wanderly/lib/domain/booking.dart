import 'package:wanderly/core/core.dart';

import 'expense.dart';
import 'trip.dart';

enum BookingKind { flight, stay, train, tour, table }

enum BookingPhase { upcoming, past, cancelled }

class Booking extends Entity {
  const Booking({
    required this.id,
    required this.tripId,
    required this.kind,
    required this.title,
    required this.provider,
    required this.code,
    required this.start,
    required this.end,
    required this.cost,
    this.cancelBy,
    this.paid = false,
    this.cancelled = false,
    this.address = '',
    this.note = '',
  });

  @override
  final String id;
  final String tripId;
  final BookingKind kind;
  final String title;
  final String provider;

  /// Confirmation code from the provider.
  final String code;
  final DateTime start;
  final DateTime end;

  /// Total price in the trip currency.
  final double cost;

  /// Last moment for a full refund; null when non-refundable.
  final DateTime? cancelBy;
  final bool paid;
  final bool cancelled;
  final String address;
  final String note;

  /// Links the booking to the expense created when it is paid.
  String get expenseId => 'booking-$id';

  int get nights => kind != BookingKind.stay
      ? 0
      : DateTime.utc(
          end.year,
          end.month,
          end.day,
        ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;

  bool isRefundable(DateTime now) =>
      !cancelled && cancelBy != null && !now.isAfter(cancelBy!);

  BookingPhase phase(DateTime now) => cancelled
      ? BookingPhase.cancelled
      : end.isBefore(now)
      ? BookingPhase.past
      : BookingPhase.upcoming;

  /// Whether the booking starts or ends on a day the trip does not cover. A
  /// checkout or landing the morning after the last day is fine.
  bool isOutside(Trip trip) =>
      start.dateOnly.isBefore(trip.start.dateOnly) ||
      end.dateOnly.isAfter(trip.dateOf(trip.days));

  ActivityKind get category => switch (kind) {
    BookingKind.flight || BookingKind.train => ActivityKind.transport,
    BookingKind.stay => ActivityKind.stay,
    BookingKind.tour => ActivityKind.sight,
    BookingKind.table => ActivityKind.food,
  };

  Booking copyWith({bool? paid, bool? cancelled}) => Booking(
    id: id,
    tripId: tripId,
    kind: kind,
    title: title,
    provider: provider,
    code: code,
    start: start,
    end: end,
    cost: cost,
    cancelBy: cancelBy,
    paid: paid ?? this.paid,
    cancelled: cancelled ?? this.cancelled,
    address: address,
    note: note,
  );

  /// The expense that paying this booking adds to [trip], split by everyone.
  Expense toExpense(Trip trip, DateTime now) => Expense(
    id: expenseId,
    tripId: tripId,
    title: title,
    category: category,
    cents: (cost * 100).round(),
    currency: trip.currency,
    date: now,
    paidBy: Trip.me,
    sharedBy: trip.travellerIds,
  );

  @override
  List<Object?> get props => [
    id,
    tripId,
    kind,
    title,
    provider,
    code,
    start,
    end,
    cost,
    cancelBy,
    paid,
    cancelled,
    address,
    note,
  ];
}

/// Bookings matching the filters: soonest first, except history which runs
/// newest first.
List<Booking> filterBookings(
  List<Booking> all, {
  required DateTime now,
  required BookingPhase phase,
  BookingKind? kind,
  String query = '',
}) {
  final needle = query.trim().toLowerCase();
  final found =
      all
          .where(
            (b) =>
                b.phase(now) == phase &&
                (kind == null || b.kind == kind) &&
                '${b.title} ${b.provider} ${b.code}'.toLowerCase().contains(
                  needle,
                ),
          )
          .toList()
        ..sort((a, b) => a.start.compareTo(b.start));
  return phase == BookingPhase.upcoming ? found : found.reversed.toList();
}

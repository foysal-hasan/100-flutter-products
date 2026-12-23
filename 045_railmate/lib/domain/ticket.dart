import 'package:railmate/core/core.dart';

import 'fares.dart';
import 'journey.dart';
import 'live.dart';
import 'network.dart';

class SeatReservation extends Equatable {
  const SeatReservation(this.coach, this.seats);

  /// Coach letter.
  final String coach;
  final List<int> seats;

  String get label =>
      'Coach $coach, seat${seats.length == 1 ? '' : 's'} ${seats.join(', ')}';

  @override
  List<Object?> get props => [coach, seats];
}

class TicketLeg extends Equatable {
  const TicketLeg({
    required this.trainId,
    required this.from,
    required this.to,
    this.reservation,
  });

  final String trainId;
  final String from;
  final String to;
  final SeatReservation? reservation;

  @override
  List<Object?> get props => [trainId, from, to, reservation];
}

enum TicketPhase { upcoming, travelling, used, refunded }

class RailTicket extends Entity {
  const RailTicket({
    required this.id,
    required this.legs,
    required this.date,
    required this.type,
    required this.coach,
    required this.cents,
    required this.boughtAt,
    this.adults = 1,
    this.children = 0,
    this.passId,
    this.refundCents,
    this.claimCents,
  });

  static const claimWindow = Duration(days: 28);

  @override
  final String id;
  final List<TicketLeg> legs;
  final DateTime date;
  final FareType type;
  final CoachClass coach;
  final int cents;
  final DateTime boughtAt;
  final int adults;
  final int children;

  /// Pass that paid for the trip.
  final String? passId;
  final int? refundCents;

  /// Delay compensation already claimed.
  final int? claimCents;

  String get from => legs.first.from;
  String get to => legs.last.to;
  bool get isRefunded => refundCents != null;

  /// The journey with its trains, or null when one no longer exists.
  Journey? journey(Train? Function(String id) trainOf) {
    final result = <JourneyLeg>[];
    for (final leg in legs) {
      final train = trainOf(leg.trainId);
      if (train == null || !train.serves(leg.from, leg.to)) return null;
      result.add(JourneyLeg(train: train, from: leg.from, to: leg.to));
    }
    return Journey(result);
  }

  DateTime departureOf(Journey journey) =>
      DateTime(date.year, date.month, date.day, 0, journey.departs);
  DateTime arrivalOf(Journey journey) =>
      DateTime(date.year, date.month, date.day, 0, journey.arrives);

  TicketPhase phase(Journey journey, DateTime now) => isRefunded
      ? TicketPhase.refunded
      : now.isBefore(departureOf(journey))
      ? TicketPhase.upcoming
      : now.isBefore(arrivalOf(journey))
      ? TicketPhase.travelling
      : TicketPhase.used;

  /// Cents returned when handed back at [now]; null when not possible.
  int? refundAt(Journey journey, DateTime now) {
    final fee = type.refundFee;
    if (isRefunded ||
        fee == null ||
        cents == 0 ||
        !now.isBefore(departureOf(journey))) {
      return null;
    }
    return cents > fee ? cents - fee : 0;
  }

  /// Delay compensation that can still be claimed, in cents; zero when none.
  int claimable(Journey journey, List<Train> trains, DateTime now) {
    final arrival = arrivalOf(journey);
    if (isRefunded || claimCents != null || cents == 0) return 0;
    final delay = arrivalDelay(journey, date, trains);
    if (now.isBefore(arrival.add(Duration(minutes: delay)))) return 0;
    if (now.isAfter(arrival.add(claimWindow))) return 0;
    return (cents * compensationShare(delay)).round();
  }

  RailTicket copyWith({int? refundCents, int? claimCents}) => RailTicket(
    id: id,
    legs: legs,
    date: date,
    type: type,
    coach: coach,
    cents: cents,
    boughtAt: boughtAt,
    adults: adults,
    children: children,
    passId: passId,
    refundCents: refundCents ?? this.refundCents,
    claimCents: claimCents ?? this.claimCents,
  );

  @override
  List<Object?> get props => [
    id, legs, date, type, coach, cents, boughtAt, adults, children, passId, //
    refundCents, claimCents,
  ];
}

/// A route the traveller takes often.
class SavedRoute extends Entity {
  const SavedRoute({
    required this.id,
    required this.name,
    required this.from,
    required this.to,
    required this.minutes,
    this.days = const {1, 2, 3, 4, 5},
  });

  @override
  final String id;
  final String name;
  final String from;
  final String to;

  /// Usual departure in minutes after midnight.
  final int minutes;

  /// ISO weekdays, Monday is 1.
  final Set<int> days;

  bool isOn(DateTime date) => days.contains(date.weekday);

  @override
  List<Object?> get props => [id, name, from, to, minutes, days];
}

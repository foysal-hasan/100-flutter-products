import 'package:skybound/core/core.dart';

import 'flight.dart';

enum CabinClass {
  economy('Economy', 1),
  premium('Premium', 1.7),
  business('Business', 3.4);

  const CabinClass(this.label, this.multiplier);

  final String label;
  final double multiplier;
}

/// What a ticket includes, on top of the seat in the chosen cabin.
enum FareFamily {
  light('Light', 1, bags: 0, freeSeats: false, changeFee: null, refund: 0),
  standard(
    'Standard',
    1.15,
    bags: 1,
    freeSeats: false,
    changeFee: 60,
    refund: 0.5,
  ),
  flex('Flex', 1.35, bags: 2, freeSeats: true, changeFee: 0, refund: 1);

  const FareFamily(
    this.label,
    this.multiplier, {
    required this.bags,
    required this.freeSeats,
    required this.changeFee,
    required this.refund,
  });

  final String label;
  final double multiplier;

  /// Checked bags included per passenger.
  final int bags;
  final bool freeSeats;

  /// Dollars per passenger; null when changes are not allowed.
  final int? changeFee;

  /// Share returned on cancellation before departure.
  final double refund;
}

enum PassengerType {
  adult('Adult', 1),
  child('Child', 0.75),
  infant('Infant', 0.10);

  const PassengerType(this.label, this.share);

  final String label;

  /// Share of the adult fare.
  final double share;
}

int _hash(String text) =>
    text.codeUnits.fold(7, (h, c) => (h * 31 + c) % 1000003);

/// Adult fare in whole dollars for [flight] on [date], bought [today]. Busy
/// weekdays and late purchases cost more; midweek and early booking cost less.
int fareOn(
  Flight flight,
  DateTime date, {
  required DateTime today,
  CabinClass cabin = CabinClass.economy,
  FareFamily family = FareFamily.light,
}) {
  final weekday = switch (date.weekday) {
    DateTime.friday || DateTime.sunday => 1.18,
    DateTime.tuesday || DateTime.wednesday => 0.88,
    _ => 1.0,
  };
  final ahead = DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  final advance = switch (ahead) {
    >= 60 => 0.85,
    >= 21 => 1.0,
    >= 7 => 1.2,
    _ => 1.5,
  };
  final demand =
      0.94 +
      _hash('${flight.id}${date.year}${date.month}${date.day}') % 13 / 100;
  return (flight.price *
          weekday *
          advance *
          demand *
          cabin.multiplier *
          family.multiplier)
      .round();
}

/// Lowest economy fare of a route on [date], or null without flights.
int? cheapestOn(
  List<Flight> all, {
  required String from,
  required String to,
  required DateTime date,
  required DateTime today,
  CabinClass cabin = CabinClass.economy,
}) {
  int? best;
  for (final f in all) {
    if (f.from != from || f.to != to) continue;
    final fare = fareOn(f, date, today: today, cabin: cabin);
    if (best == null || fare < best) best = fare;
  }
  return best;
}

/// How a fare compares with the other days of the same period.
enum FareLevel { low, typical, high }

FareLevel fareLevel(int fare, List<int> period) {
  if (period.length < 3) return FareLevel.typical;
  final sorted = [...period]..sort();
  if (fare <= sorted[(sorted.length - 1) ~/ 3]) return FareLevel.low;
  if (fare >= sorted[(sorted.length - 1) * 2 ~/ 3 + 1]) return FareLevel.high;
  return FareLevel.typical;
}

/// Follows the cheapest fare of a route on a date.
class FareWatch extends Entity {
  const FareWatch({
    required this.id,
    required this.from,
    required this.to,
    required this.date,
    required this.target,
    required this.startPrice,
  });

  @override
  final String id;
  final String from;
  final String to;
  final DateTime date;

  /// Alert at or below this price in dollars.
  final int target;

  /// Fare when the watch was created.
  final int startPrice;

  bool isExpired(DateTime now) => date.isBefore(now.dateOnly);

  FareWatch withTarget(int target) => FareWatch(
    id: id,
    from: from,
    to: to,
    date: date,
    target: target,
    startPrice: startPrice,
  );

  @override
  List<Object?> get props => [id, from, to, date, target, startPrice];
}

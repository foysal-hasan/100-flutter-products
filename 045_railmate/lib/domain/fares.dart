import 'package:railmate/core/core.dart';

import 'journey.dart';
import 'network.dart';

enum CoachClass {
  standard('Standard', 1),
  first('First', 1.7);

  const CoachClass(this.label, this.multiplier);

  final String label;
  final double multiplier;
}

enum FareType {
  advance('Advance', 0.7, 'This train only, no refund'),
  offPeak('Off-peak', 0.9, r'Outside rush hour, refund less $10'),
  anytime('Anytime', 1.25, r'Any train that day, refund less $5');

  const FareType(this.label, this.multiplier, this.terms);

  final String label;
  final double multiplier;
  final String terms;

  /// Cents kept on a refund; null when there is none.
  int? get refundFee => switch (this) {
    advance => null,
    offPeak => 1000,
    anytime => 500,
  };
}

/// Discount cards. Children always travel for half.
enum Railcard {
  none('No railcard', 0),
  youth('Youth card', 0.34),
  senior('Senior card', 0.34),
  duo('Duo card, two adults', 0.34);

  const Railcard(this.label, this.discount);

  final String label;
  final double discount;

  bool appliesTo(int adults) => switch (this) {
    none => false,
    duo => adults == 2,
    _ => true,
  };
}

/// Weekday rush hours: 06:30 to 09:30 and 16:00 to 18:30.
bool isPeak(DateTime date, int minutes) =>
    date.weekday <= DateTime.friday &&
    ((minutes >= 390 && minutes < 570) || (minutes >= 960 && minutes < 1110));

/// Track length of a journey in kilometres.
double journeyKm(Journey journey, Map<String, Station> stations) {
  var km = 0.0;
  for (final leg in journey.legs) {
    final stops = leg.stops;
    for (var i = 1; i < stops.length; i++) {
      final a = stations[stops[i - 1].stationId];
      final b = stations[stops[i].stationId];
      if (a != null && b != null) km += a.distanceTo(b);
    }
  }
  return km;
}

/// Why [type] is not sold for this journey, or null.
String? fareProblem(
  FareType type,
  Journey journey,
  DateTime date,
  DateTime now,
) => switch (type) {
  FareType.advance when !date.dateOnly.isAfter(now.dateOnly) =>
    'Sold until the day before',
  FareType.offPeak when isPeak(date, journey.departs) =>
    'Not valid in rush hour',
  _ => null,
};

/// Price in cents for the whole party.
int fareCents({
  required double km,
  required FareType type,
  CoachClass coach = CoachClass.standard,
  int adults = 1,
  int children = 0,
  Railcard card = Railcard.none,
}) {
  final base = (250 + km * 21) * type.multiplier * coach.multiplier;
  final adult = card.appliesTo(adults) ? base * (1 - card.discount) : base;
  int round(double cents) => (cents / 10).round() * 10;
  return round(adult) * adults + round(base / 2) * children;
}

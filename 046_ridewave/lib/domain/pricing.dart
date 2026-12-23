import 'dart:math' as math;

import 'package:ridewave/core/core.dart';

enum RideType {
  moto('Moto', 'Fast and light, helmet included', 1, 120, 55, 2),
  wave('Wave', 'Everyday cars for up to four', 4, 250, 110, 3),
  comfort('Comfort', 'Newer cars, top-rated drivers', 4, 380, 155, 5),
  van('Van XL', 'Six seats and room for luggage', 6, 500, 205, 7);

  const RideType(
    this.label,
    this.pitch,
    this.seats,
    this.baseCents,
    this.perKmCents,
    this.etaMinutes,
  );

  final String label;
  final String pitch;
  final int seats;
  final int baseCents;
  final int perKmCents;
  final int etaMinutes;
}

/// A percentage discount with a cap, a minimum fare and a limited number of
/// uses.
class Promo extends Entity {
  const Promo({
    required this.id,
    required this.code,
    required this.title,
    required this.percentOff,
    required this.capCents,
    required this.minFareCents,
    required this.expires,
    required this.usesLeft,
    this.claimed = false,
  });

  @override
  final String id;
  final String code;
  final String title;
  final int percentOff;
  final int capCents;
  final int minFareCents;
  final DateTime expires;
  final int usesLeft;

  /// Codes stay hidden until the rider enters them.
  final bool claimed;

  bool isExpired(DateTime now) => !now.isBefore(expires);
  bool isActive(DateTime now) => claimed && usesLeft > 0 && !isExpired(now);

  /// Discount on [subtotalCents], or zero when the minimum is not met.
  int discountOn(int subtotalCents) => subtotalCents < minFareCents
      ? 0
      : math.min(capCents, (subtotalCents * percentOff / 100).round());

  Promo copyWith({int? usesLeft, bool? claimed}) => Promo(
    id: id,
    code: code,
    title: title,
    percentOff: percentOff,
    capCents: capCents,
    minFareCents: minFareCents,
    expires: expires,
    usesLeft: usesLeft ?? this.usesLeft,
    claimed: claimed ?? this.claimed,
  );

  @override
  List<Object?> get props => [
    id,
    code,
    title,
    percentOff,
    capCents,
    minFareCents,
    expires,
    usesLeft,
    claimed,
  ];
}

/// Itemised price in cents.
class Fare extends Equatable {
  const Fare({
    this.base = 0,
    this.distance = 0,
    this.stops = 0,
    this.demand = 0,
    this.discount = 0,
    this.cancellation = 0,
  });

  /// Quotes a trip. Demand pricing applies to base and distance only, and the
  /// minimum fare is the base plus $1.50.
  factory Fare.quote({
    required RideType type,
    required double km,
    required DateTime at,
    int stops = 0,
    Promo? promo,
  }) {
    final distance = math.max(150, (type.perKmCents * math.max(0, km)).round());
    final stopFee = stops * stopCents;
    final demand = ((type.baseCents + distance) * (demandAt(at) - 1)).round();
    final subtotal = type.baseCents + distance + stopFee + demand;
    return Fare(
      base: type.baseCents,
      distance: distance,
      stops: stopFee,
      demand: demand,
      discount: promo != null && promo.isActive(at)
          ? promo.discountOn(subtotal)
          : 0,
    );
  }

  static const stopCents = 125;

  final int base;
  final int distance;
  final int stops;
  final int demand;
  final int discount;
  final int cancellation;

  int get total => base + distance + stops + demand + cancellation - discount;

  @override
  List<Object?> get props => [
    base,
    distance,
    stops,
    demand,
    discount,
    cancellation,
  ];
}

/// Demand multiplier: weekday rush hours and weekend nights cost more.
double demandAt(DateTime t) {
  final weekday = t.weekday <= DateTime.friday;
  if (weekday && t.hour >= 7 && t.hour < 9) return 1.2;
  if (weekday && t.hour >= 17 && t.hour < 19) return 1.3;
  final lateNight =
      (t.hour >= 22 &&
          (t.weekday == DateTime.friday || t.weekday == DateTime.saturday)) ||
      (t.hour < 2 &&
          (t.weekday == DateTime.saturday || t.weekday == DateTime.sunday));
  return lateNight ? 1.5 : 1;
}

/// Minutes behind the wheel at an average of 28 km/h plus two per stop.
int tripMinutes(double km, {int stops = 0}) =>
    math.max(1, (km / 28 * 60).round() + stops * 2);

String cents(int value) => Fmt.money(value / 100);

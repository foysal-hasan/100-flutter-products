import 'package:showtime/core/core.dart';

import 'cinema.dart';
import 'loyalty.dart';

enum Fare {
  adult('Adult', '16 and over', 1400),
  student('Student', 'Valid ID at the door', 1100),
  senior('Senior', '65 and over', 1000),
  child('Child', 'Under 16', 900);

  const Fare(this.label, this.detail, this.cents);

  final String label;
  final String detail;
  final int cents;

  bool isAllowedFor(Movie movie) => this != Fare.child || !movie.isAdultsOnly;
}

/// Seat price rules shared by every cinema.
abstract final class Pricing {
  static const premiumCents = 300;
  static const feePerSeatCents = 150;

  /// Highest applicable screening discount; discounts do not add up.
  static ({String label, int percent})? offerFor(DateTime startsAt) =>
      startsAt.weekday == DateTime.tuesday
      ? (label: 'Tuesday saver', percent: 30)
      : startsAt.hour < 16
      ? (label: 'Matinee', percent: 20)
      : null;

  static int fareCents(Fare fare, Screening screening) {
    final percent = offerFor(screening.startsAt)?.percent ?? 0;
    return (fare.cents * (100 - percent) / 100).round() +
        screening.format.surchargeCents;
  }
}

class PromoCode extends Entity {
  const PromoCode({
    required this.id,
    required this.detail,
    required this.percent,
    required this.minimumCents,
    required this.expiresAt,
  });

  /// The code itself, upper case.
  @override
  final String id;
  final String detail;
  final int percent;
  final int minimumCents;
  final DateTime expiresAt;

  /// Reason the code cannot be used now, or null.
  String? problem(int subtotalCents, DateTime now) => !expiresAt.isAfter(now)
      ? 'This code has expired'
      : subtotalCents < minimumCents
      ? 'Spend at least ${Fmt.money(minimumCents / 100)} to use this code'
      : null;

  @override
  List<Object?> get props => [id, percent, minimumCents, expiresAt];
}

/// Itemised price of an order, in cents.
class Quote extends Equatable {
  const Quote({
    required this.ticketCents,
    required this.premiumCents,
    required this.snackCents,
    required this.feeCents,
    required this.discountCents,
  });

  /// A promo code and a reward cannot be combined; the reward wins.
  factory Quote.of({
    required Screening screening,
    required Map<Fare, int> fares,
    required int premiumSeats,
    required Map<Snack, int> snacks,
    required Tier tier,
    PromoCode? promo,
    Reward? reward,
  }) {
    final tickets = fares.entries.fold<int>(
      0,
      (sum, e) => sum + Pricing.fareCents(e.key, screening) * e.value,
    );
    final seats = fares.values.fold<int>(0, (a, b) => a + b);
    final snackTotal = snacks.entries.fold<int>(
      0,
      (sum, e) => sum + e.key.cents * e.value,
    );
    final premium = premiumSeats * Pricing.premiumCents;
    final subtotal = tickets + premium + snackTotal;
    final discount = reward != null
        ? reward.discountCents(
            screening: screening,
            fares: fares,
            snacks: snacks,
          )
        : promo != null
        ? (subtotal * promo.percent / 100).round()
        : 0;
    return Quote(
      ticketCents: tickets,
      premiumCents: premium,
      snackCents: snackTotal,
      feeCents: tier.waivesFees ? 0 : seats * Pricing.feePerSeatCents,
      discountCents: discount.clamp(0, subtotal),
    );
  }

  final int ticketCents;
  final int premiumCents;
  final int snackCents;
  final int feeCents;
  final int discountCents;

  int get subtotalCents => ticketCents + premiumCents + snackCents;
  int get totalCents => subtotalCents + feeCents - discountCents;

  @override
  List<Object?> get props => [
    ticketCents,
    premiumCents,
    snackCents,
    feeCents,
    discountCents,
  ];
}

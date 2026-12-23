import 'package:stayza/core/core.dart';

import 'listing.dart';

/// Price breakdown of a stay. Weekly stays earn a discount, and a promo code
/// replaces it when it is worth more; discounts never add up.
class StayQuote extends Equatable {
  const StayQuote({
    required this.listing,
    required this.nights,
    this.promoRate = 0,
  });

  factory StayQuote.between(
    Listing listing,
    DateTime from,
    DateTime to, {
    double promoRate = 0,
  }) => StayQuote(
    listing: listing,
    nights: DateSpan(from, to).nights,
    promoRate: promoRate,
  );

  static const weeklyDiscountRate = 0.10;
  static const serviceRate = 0.12;

  final Listing listing;
  final int nights;
  final double promoRate;

  double get discountRate {
    final weekly = nights >= 7 ? weeklyDiscountRate : 0.0;
    return promoRate > weekly ? promoRate : weekly;
  }

  bool get isPromoApplied => promoRate > 0 && discountRate == promoRate;

  double get base => _cents(listing.nightly * nights);
  double get discount => _cents(base * discountRate);
  double get serviceFee => _cents((base - discount) * serviceRate);
  double get total =>
      _cents(base - discount + serviceFee + listing.cleaningFee);
  int get totalCents => (total * 100).round();

  static double _cents(double value) => (value * 100).round() / 100;

  @override
  List<Object?> get props => [listing, nights, promoRate];
}

class Promo {
  const Promo(
    this.code,
    this.rate,
    this.terms, {
    this.minNights = 1,
    this.firstStayOnly = false,
  });

  final String code;
  final double rate;
  final String terms;
  final int minNights;
  final bool firstStayOnly;

  static const all = [
    Promo('HELLO10', 0.10, '10% off stays of 2 nights or more', minNights: 2),
    Promo('SLOW15', 0.15, '15% off stays of 5 nights or more', minNights: 5),
    Promo('FIRSTKEY', 0.20, '20% off your first stay', firstStayOnly: true),
  ];

  static Promo? find(String code) =>
      all.where((p) => p.code == code.trim().toUpperCase()).firstOrNull;

  /// Why the code [text] cannot be used, or null when it applies.
  static String? problem(
    String text, {
    required int nights,
    required int pastStays,
  }) {
    final promo = find(text);
    if (promo == null) return 'This code is not valid.';
    if (nights < promo.minNights) {
      return '${promo.code} needs at least ${promo.minNights} nights.';
    }
    if (promo.firstStayOnly && pastStays > 0) {
      return '${promo.code} is for first stays only.';
    }
    return null;
  }
}

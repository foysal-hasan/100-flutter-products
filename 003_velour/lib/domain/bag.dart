import 'package:velour/core/core.dart';

import 'garment.dart';

/// Rounds an amount to whole cents.
double toCents(double amount) => (amount * 100).round() / 100;

/// Commercial rules of the house.
abstract final class StorePolicy {
  static const freeShippingFrom = 400.0;
  static const shippingFee = 25.0;
  static const promoCodes = {'ATELIER': 0.10};
  static const tailoringFee = 45.0;
  static const trialLimit = 4;
}

/// One garment, colour and size in the bag.
class BagLine extends Entity {
  const BagLine({
    required this.id,
    required this.garmentId,
    required this.name,
    required this.colour,
    required this.size,
    required this.unitPrice,
    this.isTailored = false,
  });

  static String idFor(String garmentId, String colour, String size) =>
      '$garmentId-${colour.toLowerCase()}-${size.toLowerCase()}';

  @override
  final String id;
  final String garmentId;
  final String name;
  final String colour;
  final String size;
  final double unitPrice;

  /// Hem and sleeves altered to the client's measurements.
  final bool isTailored;

  double get total => unitPrice + (isTailored ? StorePolicy.tailoringFee : 0);

  String get variant => size == 'One size' ? colour : '$colour, $size';

  BagLine tailored({required bool isTailored}) => BagLine(
    id: id,
    garmentId: garmentId,
    name: name,
    colour: colour,
    size: size,
    unitPrice: unitPrice,
    isTailored: isTailored,
  );

  @override
  List<Object?> get props => [
    id,
    garmentId,
    name,
    colour,
    size,
    unitPrice,
    isTailored,
  ];
}

/// Price breakdown in whole cents. The promo code covers garments, not
/// tailoring.
class BagSummary {
  const BagSummary._(this.subtotal, this.discount, this.shipping);

  factory BagSummary.of(List<BagLine> lines, {double discountRate = 0}) {
    final subtotal = toCents(lines.fold<double>(0, (s, l) => s + l.total));
    final garments = lines.fold<double>(0, (s, l) => s + l.unitPrice);
    final discount = toCents(garments * discountRate.clamp(0, 1));
    final isFree =
        lines.isEmpty || subtotal - discount >= StorePolicy.freeShippingFrom;
    return BagSummary._(
      subtotal,
      discount,
      isFree ? 0 : StorePolicy.shippingFee,
    );
  }

  final double subtotal;
  final double discount;
  final double shipping;

  double get total => toCents(subtotal - discount + shipping);
}

/// Discount rate for [code], or null when the code is unknown.
double? promoRate(String code) =>
    StorePolicy.promoCodes[code.trim().toUpperCase()];

/// Why [line] cannot be ordered, or null when it can.
String? lineProblem(BagLine line, List<BagLine> lines, Garment? piece) {
  if (piece == null) return 'No longer available';
  final left = piece.left(line.size);
  final wanted = lines
      .where((l) => l.garmentId == line.garmentId && l.size == line.size)
      .length;
  if (left <= 0) return 'Sold out in this size';
  return wanted > left ? 'Only $left left in ${line.size}' : null;
}

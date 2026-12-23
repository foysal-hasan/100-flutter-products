import 'package:velour/core/core.dart';

import 'garment.dart';

/// Body measurements in centimetres and the EU shoe size.
class Measurements extends Entity {
  const Measurements({
    this.id = 'me',
    required this.bust,
    required this.waist,
    required this.hip,
    required this.shoe,
  });

  static const sizes = ['XS', 'S', 'M', 'L', 'XL'];

  /// Largest bust, waist and hip each letter size is cut for.
  static const _limits = {
    'XS': (82, 64, 90),
    'S': (87, 69, 95),
    'M': (92, 74, 100),
    'L': (98, 80, 106),
    'XL': (106, 88, 114),
  };

  @override
  final String id;
  final int bust;
  final int waist;
  final int hip;
  final int shoe;

  /// The smallest size that fits where [cut] is close to the body, or null
  /// for bags and bodies beyond the size range.
  String? sizeFor(GarmentCut cut) {
    if (cut == GarmentCut.bag) return null;
    if (cut == GarmentCut.boots) return '$shoe';
    for (final MapEntry(key: size, value: (maxBust, maxWaist, maxHip))
        in _limits.entries) {
      final fits = switch (cut.slot) {
        LookSlot.bottom => waist <= maxWaist && hip <= maxHip,
        LookSlot.dress => bust <= maxBust && waist <= maxWaist && hip <= maxHip,
        _ => bust <= maxBust,
      };
      if (fits) return size;
    }
    return null;
  }

  @override
  List<Object?> get props => [id, bust, waist, hip, shoe];
}

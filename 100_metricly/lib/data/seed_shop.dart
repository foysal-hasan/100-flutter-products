import 'dart:math' as math;

import '../domain/insight.dart';
import '../domain/product.dart';

List<Product> seedProducts() {
  final random = math.Random(9);
  const rows = [
    ('Linen Apron', 'Kitchen', 3400, 212, 64, 0.02),
    ('Stoneware Mug, Set of 4', 'Kitchen', 4800, 96, 88, 0.035),
    ('Olive Wood Board', 'Kitchen', 5900, 41, 47, 0.01),
    ('Cast Iron Pan 26 cm', 'Kitchen', 8900, 130, 31, -0.012),
    ('Beeswax Candle', 'Home', 1800, 640, 120, 0.028),
    ('Wool Throw, Moss', 'Home', 11200, 58, 26, 0.045),
    ('Rattan Basket', 'Home', 4200, 77, 34, -0.02),
    ('Table Lamp Alba', 'Home', 12900, 19, 18, 0.015),
    ('Cotton Towel Set', 'Bath', 5400, 184, 52, 0.0),
    ('Cedar Soap', 'Bath', 1200, 910, 143, 0.012),
    ('Bath Salt, Fir', 'Bath', 1600, 12, 71, 0.05),
    ('Shower Brush', 'Bath', 2400, 260, 22, -0.035),
    ('Garden Gloves', 'Garden', 1900, 330, 29, -0.05),
    ('Seed Box, Herbs', 'Garden', 2700, 148, 38, -0.03),
    ('Copper Watering Can', 'Garden', 7600, 63, 14, 0.008),
    ('Terracotta Pot, Large', 'Garden', 3900, 85, 25, -0.015),
  ];
  return [
    for (final (i, r) in rows.indexed)
      () {
        final units = [
          for (var w = 0; w < 26; w++)
            math.max(
              1,
              (r.$5 *
                      (1 + r.$6 * (w - 25)).clamp(0.3, 3) *
                      (0.88 + random.nextDouble() * 0.24))
                  .round(),
            ),
        ];
        return Product(
          id: 'p${i + 1}',
          name: r.$1,
          category: r.$2,
          cents: r.$3,
          stock: r.$4,
          weeklyUnits: units,
          weeklyViews: [
            for (final u in units)
              (u * (18 + i % 5 * 4) * (0.9 + random.nextDouble() * 0.2))
                  .round(),
          ],
        );
      }(),
  ];
}

List<Cohort> seedCohorts() {
  final random = math.Random(3);
  final now = DateTime.now();
  return [
    for (var back = 9; back >= 0; back--)
      () {
        final size = 1420 - back * 46 + random.nextInt(90);
        var share = 1.0;
        final active = <int>[size];
        for (var m = 1; m <= back; m++) {
          share = m == 1
              ? 0.29 + (9 - back) * 0.008 + random.nextDouble() * 0.02
              : share * (0.84 + math.min(m, 6) * 0.018);
          active.add((size * share).round());
        }
        return Cohort(
          id: 'k$back',
          month: DateTime(now.year, now.month - back),
          size: size,
          active: active,
        );
      }(),
  ];
}

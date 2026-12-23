import 'property.dart';

/// Value range of a home from comparable listings.
class Estimate {
  const Estimate(this.low, this.high, this.comparables);

  final int low;
  final int high;
  final List<Property> comparables;

  int get middle => (low + high) ~/ 2;
}

double? _median(List<double> values) {
  if (values.isEmpty) return null;
  final sorted = [...values]..sort();
  final mid = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[mid]
      : (sorted[mid - 1] + sorted[mid]) / 2;
}

/// Median price per square foot of up to six similar homes, times the size,
/// plus or minus 5%. Homes in the same area and of the same type count first.
/// Null with fewer than three comparables.
Estimate? estimateValue(Property home, List<Property> market) {
  double distance(Property p) =>
      (p.area == home.area ? 0 : 2) +
      (p.type == home.type ? 0 : 1) +
      (p.sqft - home.sqft).abs() / home.sqft;
  final similar =
      market
          .where(
            (p) =>
                p.id != home.id &&
                p.isPublic &&
                p.sqft >= home.sqft * 0.5 &&
                p.sqft <= home.sqft * 2,
          )
          .toList()
        ..sort((a, b) => distance(a).compareTo(distance(b)));
  final chosen = similar.take(6).toList();
  if (chosen.length < 3) return null;
  final value = _median([for (final p in chosen) p.pricePerSqft])! * home.sqft;
  int round(double v) => (v / 1000).round() * 1000;
  return Estimate(round(value * 0.95), round(value * 1.05), chosen);
}

class AreaStats {
  const AreaStats(this.area, this.homes, this.medianPrice, this.perSqft);

  final String area;
  final int homes;
  final int medianPrice;
  final double perSqft;
}

List<AreaStats> areaStats(List<Property> market) {
  final public = market.where((p) => p.isPublic).toList();
  return [
    for (final area in {for (final p in public) p.area})
      () {
        final homes = public.where((p) => p.area == area).toList();
        return AreaStats(
          area,
          homes.length,
          _median([for (final p in homes) p.price.toDouble()])!.round(),
          _median([for (final p in homes) p.pricePerSqft])!,
        );
      }(),
  ]..sort((a, b) => b.medianPrice.compareTo(a.medianPrice));
}

/// What makes [home] the best of [set], for highlighting a comparison.
bool isBest(
  Property home,
  List<Property> set,
  num Function(Property p) value, {
  bool lowest = false,
}) {
  if (set.length < 2) return false;
  final values = set.map(value).toList();
  final best = values.reduce((a, b) => (lowest ? a < b : a > b) ? a : b);
  return value(home) == best && values.where((v) => v == best).length == 1;
}

/// Display unit for weights. Everything is stored in grams.
enum WeightUnit {
  metric('Kilograms', 'kg'),
  imperial('Pounds', 'lb');

  const WeightUnit(this.label, this.symbol);

  final String label;
  final String symbol;

  static const _gramsPerPound = 453.59237;

  double fromGrams(int grams) =>
      this == metric ? grams / 1000 : grams / _gramsPerPound;

  int toGrams(double value) =>
      (this == metric ? value * 1000 : value * _gramsPerPound).round();

  /// `8.4 kg` or `18.5 lb`.
  String large(int grams) => '${fromGrams(grams).toStringAsFixed(1)} $symbol';

  /// `230 g` or `8.1 oz`; one kilogram and more switches to the large unit.
  String small(int grams) => grams >= 1000
      ? large(grams)
      : this == metric
      ? '$grams g'
      : '${(grams / 28.3495).toStringAsFixed(1)} oz';
}

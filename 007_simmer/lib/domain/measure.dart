enum MeasureSystem { metric, us }

enum _Kind { mass, volume }

/// Kitchen units and their size in grams or millilitres.
const Map<String, (_Kind, double)> _units = {
  'g': (_Kind.mass, 1),
  'kg': (_Kind.mass, 1000),
  'oz': (_Kind.mass, 28.35),
  'lb': (_Kind.mass, 453.6),
  'ml': (_Kind.volume, 1),
  'l': (_Kind.volume, 1000),
  'tsp': (_Kind.volume, 5),
  'tbsp': (_Kind.volume, 15),
  'cup': (_Kind.volume, 240),
};

/// Units offered when writing a recipe. Empty means a plain count.
const kitchenUnits = ['', 'g', 'kg', 'ml', 'l', 'tsp', 'tbsp', 'cup'];

/// Rounds to quarters below 10 and to whole numbers above.
String formatAmount(double value) {
  if (value >= 10) return value.round().toString();
  final quarters = (value * 4).round().clamp(1, 40);
  final whole = quarters ~/ 4;
  final fraction = const ['', '¼', '½', '¾'][quarters % 4];
  return whole == 0 ? fraction : '$whole$fraction';
}

/// Readable quantity in [system]. Spoons and cups are used by both systems;
/// zero means "to taste".
String formatQuantity(
  double amount,
  String unit, [
  MeasureSystem system = MeasureSystem.metric,
]) {
  if (amount <= 0) return 'to taste';
  final known = _units[unit];
  if (known == null) {
    final value = formatAmount(amount);
    return unit.isEmpty ? value : '$value $unit';
  }
  final (kind, size) = known;
  final base = amount * size;
  if (const {'tsp', 'tbsp', 'cup'}.contains(unit)) {
    return _named(amount, unit);
  }
  return switch ((system, kind)) {
    (MeasureSystem.metric, _Kind.mass) =>
      base >= 1000 ? '${_decimal(base / 1000)} kg' : '${_metric(base)} g',
    (MeasureSystem.metric, _Kind.volume) =>
      base >= 1000 ? '${_decimal(base / 1000)} l' : '${_metric(base)} ml',
    (MeasureSystem.us, _Kind.mass) =>
      base >= 453
          ? '${formatAmount(base / 453.6)} lb'
          : '${formatAmount(base / 28.35)} oz',
    (MeasureSystem.us, _Kind.volume) =>
      base >= 59
          ? _named(base / 240, 'cup')
          : base >= 14
          ? _named(base / 15, 'tbsp')
          : _named(base / 5, 'tsp'),
  };
}

String _named(double amount, String unit) {
  final value = formatAmount(amount);
  return unit == 'cup' && amount > 1.1 ? '$value cups' : '$value $unit';
}

String _metric(double value) =>
    value < 10 ? formatAmount(value) : value.round().toString();

String _decimal(double value) {
  final text = value.toStringAsFixed(2);
  return text.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// Adds two quantities when their units measure the same thing. The result is
/// in [unitA]. Returns null when they cannot be combined.
double? addQuantities(double a, String unitA, double b, String unitB) {
  if (unitA == unitB) return a + b;
  final from = _units[unitB];
  final to = _units[unitA];
  if (from == null || to == null || from.$1 != to.$1) return null;
  return a + b * from.$2 / to.$2;
}

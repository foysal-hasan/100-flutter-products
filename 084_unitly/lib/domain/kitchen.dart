import 'package:unitly/core/core.dart';

import 'mixed.dart';
import 'units.dart';

/// Weight of one millilitre in grams. Scooped and levelled for dry goods.
enum Ingredient {
  water('Water', 1),
  milk('Milk', 1.03),
  cream('Cream', 1.01),
  oil('Oil', 0.92),
  butter('Butter', 0.96),
  honey('Honey', 1.42),
  yogurt('Yogurt', 1.04),
  flour('Plain flour', 0.53),
  wholemeal('Wholemeal flour', 0.51),
  sugar('White sugar', 0.85),
  brownSugar('Brown sugar', 0.93),
  icingSugar('Icing sugar', 0.51),
  cocoa('Cocoa powder', 0.42),
  oats('Rolled oats', 0.38),
  rice('Uncooked rice', 0.78),
  almonds('Ground almonds', 0.41),
  chocolate('Chocolate chips', 0.72),
  salt('Table salt', 1.22),
  bakingPowder('Baking powder', 0.92),
  cheese('Grated cheese', 0.42);

  const Ingredient(this.label, this.gramsPerMl);

  final String label;
  final double gramsPerMl;

  double toGrams(double amount, Unit volume) =>
      volume.toBase(amount) * 1000 * gramsPerMl;

  double toVolume(double grams, Unit volume) =>
      volume.fromBase(grams / gramsPerMl / 1000);
}

/// Oven settings, rounded the way cookbooks print them.
({int celsius, int fahrenheit, int fan, String gas}) ovenSetting(int celsius) {
  int round(num value, int to) => (value / to).round() * to;
  const gas = [
    (110, '¼'),
    (130, '½'),
    (140, '1'),
    (150, '2'),
    (170, '3'),
    (180, '4'),
    (190, '5'),
    (200, '6'),
    (220, '7'),
    (230, '8'),
    (240, '9'),
  ];
  final mark = gas.reduce(
    (a, b) => (b.$1 - celsius).abs() < (a.$1 - celsius).abs() ? b : a,
  );
  return (
    celsius: celsius,
    fahrenheit: round(celsius * 9 / 5 + 32, 25),
    fan: celsius - 20,
    gas: mark.$2,
  );
}

class RecipeLine extends Equatable {
  const RecipeLine({
    required this.name,
    required this.amount,
    this.unit = '',
    this.ingredient,
  });

  final String name;
  final double amount;

  /// Volume or mass symbol; empty for counted things such as eggs.
  final String unit;

  /// Allows switching between volume and weight.
  final Ingredient? ingredient;

  @override
  List<Object?> get props => [name, amount, unit, ingredient];
}

class Recipe extends Entity {
  const Recipe({
    required this.id,
    required this.name,
    required this.servings,
    required this.lines,
    this.ovenCelsius,
  });

  @override
  final String id;
  final String name;
  final int servings;
  final List<RecipeLine> lines;
  final int? ovenCelsius;

  @override
  List<Object?> get props => [id, name, servings, lines, ovenCelsius];
}

enum RecipeUnits {
  written('As written'),
  metric('Metric'),
  us('US cups');

  const RecipeUnits(this.label);

  final String label;
}

/// Amount of [line] scaled by [factor] in the chosen units, for example
/// `1 1/2 cup` or `195 g`.
String lineAmount(RecipeLine line, double factor, RecipeUnits units) {
  final amount = line.amount * factor;
  if (line.unit.isEmpty) return _fraction(amount);
  final volumes = UnitCategory.volume.units;
  final masses = UnitCategory.mass.units;
  final volume = volumes.where((u) => u.symbol == line.unit).firstOrNull;
  final mass = masses.where((u) => u.symbol == line.unit).firstOrNull;
  final ingredient = line.ingredient;
  switch (units) {
    case RecipeUnits.metric:
      // Spoons are small enough to keep in every kitchen.
      if (line.unit == 'tsp' || line.unit == 'tbsp') break;
      if (volume != null && ingredient != null) {
        return _metric(ingredient.toGrams(amount, volume), 'g', 'kg');
      }
      if (volume != null) {
        return _metric(volume.toBase(amount) * 1000, 'ml', 'l');
      }
      return _metric(mass!.toBase(amount) * 1000, 'g', 'kg');
    case RecipeUnits.us:
      final ml = volume != null
          ? volume.toBase(amount) * 1000
          : ingredient == null
          ? null
          : mass!.toBase(amount) * 1000 / ingredient.gramsPerMl;
      if (ml != null) return _cups(ml);
      return '${_fraction(UnitCategory.mass.unit('oz').fromBase(mass!.toBase(amount)))} oz';
    case RecipeUnits.written:
      break;
  }
  final isMetric = const {'g', 'kg', 'mL', 'L'}.contains(line.unit);
  return '${isMetric ? formatValue(_neat(amount)) : _fraction(amount)} ${line.unit}';
}

String _metric(double amount, String small, String large) => amount >= 1000
    ? '${formatValue((amount / 10).round() / 100)} $large'
    : '${formatValue(_neat(amount))} $small';

/// Rounds to what a kitchen scale can show.
double _neat(double v) => switch (v) {
  >= 100 => (v / 5).round() * 5,
  >= 10 => v.roundToDouble(),
  _ => (v * 10).round() / 10,
};

String _cups(double ml) {
  const cup = 236.5882365;
  if (ml >= cup / 4 - 1) return '${_fraction(ml / cup)} cup';
  final spoon = cup / 16;
  return ml >= spoon - 1
      ? '${_fraction(ml / spoon)} tbsp'
      : '${_fraction(ml / (spoon / 3))} tsp';
}

/// Nearest quarter or third, never rounding a real amount down to nothing.
String _fraction(double value) {
  if (value <= 0) return '0';
  final quarters = (value * 4).round();
  final thirds = (value * 3).round();
  final usesThirds =
      (value - thirds / 3).abs() < (value - quarters / 4).abs() - 1e-9;
  if (!usesThirds && quarters == 0) return fractionText(1, 8);
  return usesThirds ? fractionText(thirds, 3) : fractionText(quarters, 4);
}

import 'package:pulsefit/core/core.dart';

/// Loads are stored in kilograms and converted for display.
enum WeightUnit {
  kg('kg', 1, 2.5, [25, 20, 15, 10, 5, 2.5, 1.25], [20, 15, 10]),
  lb('lb', 2.2046226218, 5, [45, 35, 25, 10, 5, 2.5], [45, 35, 15]);

  const WeightUnit(this.label, this.perKg, this.step, this.plates, this.bars);

  final String label;
  final double perKg;

  /// Smallest load change offered in the logger.
  final double step;
  final List<double> plates;
  final List<double> bars;

  double fromKg(double kg) => kg * perKg;
  double toKg(double value) => value / perKg;

  /// Moves [kg] by [steps] increments, landing on a loadable number.
  double nudge(double kg, int steps) {
    final value = fromKg(kg) / step;
    final snapped = steps > 0
        ? (value + 0.001).floor() + steps
        : (value - 0.001).ceil() + steps;
    return toKg((snapped * step).clamp(0, fromKg(500)));
  }

  String number(double kg) {
    final value = (fromKg(kg) * 10).round() / 10;
    return Fmt.number(value, decimals: value % 1 == 0 ? 0 : 1);
  }

  String format(double kg) => '${number(kg)} $label';

  String load(double kg) => kg <= 0 ? 'Bodyweight' : format(kg);

  /// Compact volume, for example `12.4k kg`.
  String volume(double kg) {
    final value = fromKg(kg);
    return value >= 10000
        ? '${(value / 1000).toStringAsFixed(1)}k $label'
        : '${Fmt.number(value)} $label';
  }
}

class PlateLoad extends Equatable {
  const PlateLoad(this.perSide, this.missing);

  /// Plates for one side of the bar, heaviest first.
  final List<double> perSide;

  /// Total load that cannot be made with the available plates.
  final double missing;

  @override
  List<Object?> get props => [perSide, missing];
}

/// Splits [total] over both sides of [bar]. Null when the bar is too heavy.
PlateLoad? loadBar(double total, double bar, List<double> plates) {
  if (total < bar) return null;
  var side = (total - bar) / 2;
  final result = <double>[];
  for (final plate in plates) {
    while (side >= plate - 0.001) {
      result.add(plate);
      side -= plate;
    }
  }
  return PlateLoad(result, side < 0.01 ? 0 : side * 2);
}

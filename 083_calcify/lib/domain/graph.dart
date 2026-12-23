import 'package:calcify/core/core.dart';

import 'expression.dart';

/// A plotted function of x.
class Plot extends Entity {
  const Plot({
    required this.id,
    required this.expression,
    required this.color,
    this.isVisible = true,
  });

  @override
  final String id;
  final String expression;

  /// Index into the plot palette.
  final int color;
  final bool isVisible;

  /// Undefined points return null, leaving a gap in the curve.
  double? at(double x) {
    try {
      return evaluate(expression, variables: {'x': x}, degrees: false);
    } on FormatException {
      return null;
    }
  }

  @override
  List<Object?> get props => [id, expression, color, isVisible];
}

String? plotError(String expression) {
  if (expression.trim().isEmpty) return 'Enter a function of x';
  final unknown = variablesIn(expression).where((n) => n != 'x');
  if (unknown.isNotEmpty) return 'Only x is allowed, found "${unknown.first}"';
  for (final x in const [1.0, 0.3, -2.0, 7.0]) {
    try {
      evaluate(expression, variables: {'x': x}, degrees: false);
      return null;
    } on FormatException catch (error) {
      if (x == 7.0) return error.message;
    }
  }
  return null;
}

/// Zeros of [f] between [from] and [to]: sign changes narrowed by bisection.
/// Jumps such as tan at 90 degrees change sign without a zero and are skipped.
List<double> findRoots(
  double? Function(double x) f,
  double from,
  double to, {
  int steps = 240,
}) {
  final roots = <double>[];
  void add(double x) {
    final gap = (to - from) / steps;
    if (roots.isEmpty || (x - roots.last).abs() > gap / 2) roots.add(x);
  }

  var x0 = from;
  var y0 = f(x0);
  for (var i = 1; i <= steps; i++) {
    final x1 = from + (to - from) * i / steps;
    final y1 = f(x1);
    if (y0 != null && y1 != null) {
      if (y0.abs() < 1e-12) {
        add(x0);
      } else if (y0.sign != y1.sign && y1.abs() >= 1e-12) {
        var (low, high, lowSign) = (x0, x1, y0.sign);
        for (var n = 0; n < 60; n++) {
          final mid = (low + high) / 2;
          final y = f(mid);
          if (y == null) break;
          y.sign == lowSign ? low = mid : high = mid;
        }
        final root = (low + high) / 2;
        final value = f(root);
        if (value != null && value.abs() < 1e-6 * (1 + y0.abs() + y1.abs())) {
          add(root);
        }
      }
    }
    (x0, y0) = (x1, y1);
  }
  if (y0 != null && y0.abs() < 1e-12) add(x0);
  return roots;
}

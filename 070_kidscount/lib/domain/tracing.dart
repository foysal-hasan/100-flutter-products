import 'dart:math';

typedef Spot = ({double x, double y});

/// Strokes of each numeral in writing order, as corners in a unit square.
/// Curves are given by enough points to look round.
final Map<int, List<List<Spot>>> numeralStrokes = {
  0: [_arc(0.5, 0.5, 0.27, 0.4, -90, -450)],
  1: [
    [(x: 0.34, y: 0.27), (x: 0.55, y: 0.1), (x: 0.55, y: 0.9)],
  ],
  2: [
    [
      ..._arc(0.5, 0.34, 0.25, 0.24, -170, 35),
      (x: 0.26, y: 0.9),
      (x: 0.78, y: 0.9),
    ],
  ],
  3: [
    [
      ..._arc(0.48, 0.3, 0.23, 0.2, -150, 80),
      ..._arc(0.48, 0.7, 0.27, 0.2, -80, 150),
    ],
  ],
  4: [
    [(x: 0.6, y: 0.1), (x: 0.22, y: 0.64), (x: 0.82, y: 0.64)],
    [(x: 0.64, y: 0.38), (x: 0.64, y: 0.92)],
  ],
  5: [
    [
      (x: 0.34, y: 0.1),
      (x: 0.31, y: 0.46),
      ..._arc(0.47, 0.65, 0.27, 0.25, -115, 145),
    ],
    [(x: 0.34, y: 0.1), (x: 0.74, y: 0.1)],
  ],
  6: [
    [
      (x: 0.66, y: 0.1),
      (x: 0.42, y: 0.3),
      (x: 0.29, y: 0.52),
      ..._arc(0.5, 0.66, 0.24, 0.24, 190, -170),
    ],
  ],
  7: [
    [(x: 0.24, y: 0.1), (x: 0.78, y: 0.1), (x: 0.42, y: 0.92)],
  ],
  8: [
    [
      ..._arc(0.5, 0.29, 0.2, 0.19, -30, -270),
      ..._arc(0.5, 0.7, 0.25, 0.22, -90, 270),
      ..._arc(0.5, 0.29, 0.2, 0.19, 90, -30),
    ],
  ],
  9: [
    [
      ..._arc(0.5, 0.33, 0.23, 0.23, -10, -360),
      (x: 0.73, y: 0.36),
      (x: 0.68, y: 0.92),
    ],
  ],
};

/// Points on an ellipse from [from] to [to] degrees, clockwise when rising.
List<Spot> _arc(
  double cx,
  double cy,
  double rx,
  double ry,
  double from,
  double to,
) {
  final steps = ((to - from).abs() / 12).ceil();
  return [
    for (var i = 0; i <= steps; i++)
      () {
        final a = (from + (to - from) * i / steps) * pi / 180;
        return (x: cx + rx * cos(a), y: cy + ry * sin(a));
      }(),
  ];
}

/// Splits a stroke into evenly spaced spots.
List<Spot> sampleStroke(List<Spot> corners, {double spacing = 0.035}) {
  final spots = <Spot>[corners.first];
  for (var i = 1; i < corners.length; i++) {
    final a = corners[i - 1], b = corners[i];
    final length = sqrt(pow(b.x - a.x, 2) + pow(b.y - a.y, 2));
    final parts = (length / spacing).ceil();
    for (var p = 1; p <= parts; p++) {
      spots.add((
        x: a.x + (b.x - a.x) * p / parts,
        y: a.y + (b.y - a.y) * p / parts,
      ));
    }
  }
  return spots;
}

/// Follows a finger along a numeral. The line has to be drawn in the right
/// direction; leaving the path only pauses it.
class NumeralTracer {
  NumeralTracer(this.numeral)
    : strokes = [for (final s in numeralStrokes[numeral]!) sampleStroke(s)];

  final int numeral;
  final List<List<Spot>> strokes;

  /// How far off the line a small finger may be.
  static const tolerance = 0.11;
  static const _lookAhead = 4;

  int stroke = 0;

  /// Spots reached on the current stroke.
  int reached = 0;
  int _touches = 0;
  int _strays = 0;

  bool get isDone => stroke >= strokes.length;

  /// Where to put the finger next; null when finished.
  Spot? get target =>
      isDone ? null : strokes[stroke][min(reached, strokes[stroke].length - 1)];

  /// Drawn mostly on the line.
  bool get isNeat => _touches == 0 || _strays / _touches < 0.3;

  /// Moves the finger to ([x], [y]). Returns true when it made progress.
  bool touch(double x, double y) {
    if (isDone) return false;
    final line = strokes[stroke];
    double distance(Spot s) => sqrt(pow(s.x - x, 2) + pow(s.y - y, 2));
    _touches++;
    var advanced = false;
    // Only a few spots ahead count, so crossing lines cannot skip a loop.
    final end = min(reached + _lookAhead, line.length);
    for (var i = end - 1; i >= reached; i--) {
      if (distance(line[i]) <= tolerance) {
        reached = i + 1;
        advanced = true;
        break;
      }
    }
    if (!advanced && !line.any((s) => distance(s) <= tolerance * 1.4)) {
      _strays++;
    }
    if (reached >= line.length) {
      stroke++;
      reached = 0;
    }
    return advanced;
  }
}

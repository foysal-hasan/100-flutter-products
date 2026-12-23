import 'package:scanvault/core/core.dart';

import 'geometry.dart';

/// Handwriting captured on the pad. Points are shares of a 2 to 1 box.
class Signature extends Entity {
  const Signature({
    required this.id,
    required this.name,
    required this.strokes,
    this.colorValue = 0xFF1D3FA8,
  });

  @override
  final String id;
  final String name;
  final List<List<Point>> strokes;
  final int colorValue;

  @override
  List<Object?> get props => [id, name, strokes, colorValue];
}

/// A signature placed on a page. It keeps its own copy of the strokes, so
/// deleting the signature never changes signed documents.
class Stamp extends Equatable {
  const Stamp({
    required this.strokes,
    required this.colorValue,
    required this.center,
    this.width = 0.42,
  });

  final List<List<Point>> strokes;
  final int colorValue;

  /// Position on the page, as shares of its size.
  final Point center;

  /// Share of the page width.
  final double width;

  Stamp copyWith({Point? center, double? width}) => Stamp(
    strokes: strokes,
    colorValue: colorValue,
    center: center == null
        ? this.center
        : (x: center.x.clamp(0.0, 1.0), y: center.y.clamp(0.0, 1.0)),
    width: (width ?? this.width).clamp(0.15, 0.9),
  );

  @override
  List<Object?> get props => [strokes, colorValue, center, width];
}

/// Shifts and scales [strokes] to fill the box with a small margin, keeping
/// their proportions. [aspect] is the width of the pad divided by its height.
List<List<Point>> fitStrokes(List<List<Point>> strokes, {double aspect = 2}) {
  final points = strokes.expand((s) => s).toList();
  if (points.isEmpty) return const [];
  double least(double Function(Point) of) =>
      points.map(of).reduce((a, b) => a < b ? a : b);
  double most(double Function(Point) of) =>
      points.map(of).reduce((a, b) => a > b ? a : b);
  final left = least((p) => p.x);
  final top = least((p) => p.y);
  // Measured in units of the pad height, so both axes share one scale.
  final width = (most((p) => p.x) - left) * aspect;
  final height = most((p) => p.y) - top;
  final scale = [
    if (width > 0) 0.92 * aspect / width,
    if (height > 0) 0.92 / height,
  ].fold<double>(double.infinity, (a, b) => a < b ? a : b);
  if (scale.isInfinite) return strokes;
  final dx = (aspect - width * scale) / 2;
  final dy = (1 - height * scale) / 2;
  return [
    for (final stroke in strokes)
      [
        for (final p in stroke)
          (
            x: ((p.x - left) * aspect * scale + dx) / aspect,
            y: (p.y - top) * scale + dy,
          ),
      ],
  ];
}

typedef Point = ({double x, double y});

/// Four corners in reading order: top left, top right, bottom right, bottom
/// left. Coordinates are shares of the image, from 0 to 1.
class Quad {
  const Quad(this.corners);

  static const full = Quad([
    (x: 0, y: 0),
    (x: 1, y: 0),
    (x: 1, y: 1),
    (x: 0, y: 1),
  ]);

  /// Always four.
  final List<Point> corners;

  Quad withCorner(int index, Point value) => Quad([
    for (final (i, corner) in corners.indexed)
      i == index
          ? (x: value.x.clamp(0.0, 1.0), y: value.y.clamp(0.0, 1.0))
          : corner,
  ]);

  /// Shoelace area; negative when the corners run counter-clockwise.
  double get area {
    var sum = 0.0;
    for (var i = 0; i < 4; i++) {
      final a = corners[i];
      final b = corners[(i + 1) % 4];
      sum += a.x * b.y - b.x * a.y;
    }
    return sum / 2;
  }

  /// All turns go the same way, so no corner is crossed over or dented.
  bool get isConvex {
    for (var i = 0; i < 4; i++) {
      final a = corners[i];
      final b = corners[(i + 1) % 4];
      final c = corners[(i + 2) % 4];
      final turn = (b.x - a.x) * (c.y - b.y) - (b.y - a.y) * (c.x - b.x);
      if (turn <= 1e-6) return false;
    }
    return true;
  }

  /// Large and regular enough to be flattened into a page.
  bool get isUsable => isConvex && area > 0.08;

  List<double> toList() => [
    for (final c in corners) ...[c.x, c.y],
  ];

  static Quad fromList(List<double> values) =>
      Quad([for (var i = 0; i < 8; i += 2) (x: values[i], y: values[i + 1])]);

  @override
  bool operator ==(Object other) =>
      other is Quad &&
      Iterable<int>.generate(4).every((i) => other.corners[i] == corners[i]);

  @override
  int get hashCode => Object.hashAll(corners);
}

/// Projective map of the plane, stored as a row-major 3 by 3 matrix.
class Homography {
  const Homography(this.m);

  /// Maps the unit square onto [quad].
  factory Homography.toQuad(Quad quad) {
    final [p0, p1, p2, p3] = quad.corners;
    final dx1 = p1.x - p2.x;
    final dx2 = p3.x - p2.x;
    final sx = p0.x - p1.x + p2.x - p3.x;
    final dy1 = p1.y - p2.y;
    final dy2 = p3.y - p2.y;
    final sy = p0.y - p1.y + p2.y - p3.y;
    final denominator = dx1 * dy2 - dx2 * dy1;
    final g = (sx * dy2 - dx2 * sy) / denominator;
    final h = (dx1 * sy - sx * dy1) / denominator;
    return Homography([
      p1.x - p0.x + g * p1.x,
      p3.x - p0.x + h * p3.x,
      p0.x,
      p1.y - p0.y + g * p1.y,
      p3.y - p0.y + h * p3.y,
      p0.y,
      g,
      h,
      1,
    ]);
  }

  final List<double> m;

  Point apply(Point p) {
    final w = m[6] * p.x + m[7] * p.y + m[8];
    return (
      x: (m[0] * p.x + m[1] * p.y + m[2]) / w,
      y: (m[3] * p.x + m[4] * p.y + m[5]) / w,
    );
  }

  /// Undoes this map. The scale of the matrix does not matter.
  Homography get inverse => Homography([
    m[4] * m[8] - m[5] * m[7],
    m[2] * m[7] - m[1] * m[8],
    m[1] * m[5] - m[2] * m[4],
    m[5] * m[6] - m[3] * m[8],
    m[0] * m[8] - m[2] * m[6],
    m[2] * m[3] - m[0] * m[5],
    m[3] * m[7] - m[4] * m[6],
    m[1] * m[6] - m[0] * m[7],
    m[0] * m[4] - m[1] * m[3],
  ]);
}

/// Crop chosen in a photo, expressed on the paper itself. [paper] is where the
/// sheet lies in the photo and [crop] what the user selected.
Quad cropOnPaper({required Quad paper, required Quad crop}) {
  final toPaper = Homography.toQuad(paper).inverse;
  // Rounding makes a perfect crop equal to [Quad.full].
  double tidy(double value) => (value * 1e6).roundToDouble() / 1e6;
  return Quad([
    for (final p in crop.corners.map(toPaper.apply))
      (x: tidy(p.x), y: tidy(p.y)),
  ]);
}

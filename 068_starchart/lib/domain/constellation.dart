import 'dart:math';

import 'package:starchart/core/core.dart';

import 'astronomy.dart';
import 'target.dart';

/// Temperature class from hot and blue to cool and red.
enum StarColor {
  blue('Blue-white', 0xFFB9CEFF),
  white('White', 0xFFF4F6FF),
  yellow('Yellow', 0xFFFFF0C9),
  orange('Orange', 0xFFFFD3A0),
  red('Red', 0xFFFFB08A);

  const StarColor(this.label, this.tint);
  final String label;
  final int tint;
}

class Star extends Equatable implements SkyTarget {
  const Star({
    required this.name,
    required this.constellation,
    required this.ra,
    required this.dec,
    required this.magnitude,
    this.color = StarColor.white,
    this.lightYears,
  });

  final String name;

  /// Name of the constellation it belongs to.
  final String constellation;

  /// Degrees, epoch J2000.
  final double ra;
  final double dec;
  final double magnitude;
  final StarColor color;

  /// Rounded distance; null when not listed.
  final double? lightYears;

  @override
  String get targetId => 'star:$name';
  @override
  String get title => name;
  @override
  String get subtitle => 'Star in $constellation';
  @override
  TargetKind get kind => TargetKind.star;
  @override
  double get riseAltitude => -0.567;
  @override
  Equatorial positionAt(DateTime time) => (ra: ra, dec: dec, distance: 0);
  @override
  double magnitudeAt(DateTime time) => magnitude;

  @override
  List<Object?> get props => [name, constellation, ra, dec, magnitude];
}

class Constellation extends Entity implements SkyTarget {
  const Constellation({
    required this.id,
    required this.name,
    required this.meaning,
    required this.season,
    required this.story,
    required this.tip,
    required this.stars,
    required this.lines,
  });

  @override
  final String id;
  final String name;
  final String meaning;

  /// Northern season when it stands high in the evening.
  final String season;
  final String story;

  /// How to find it.
  final String tip;
  final List<Star> stars;

  /// Pairs of indexes into [stars].
  final List<(int, int)> lines;

  Star get brightest =>
      stars.reduce((a, b) => a.magnitude <= b.magnitude ? a : b);

  /// Average direction of its stars.
  Equatorial get center {
    var x = 0.0, y = 0.0, z = 0.0;
    for (final s in stars) {
      x += cosDeg(s.dec) * cosDeg(s.ra);
      y += cosDeg(s.dec) * sinDeg(s.ra);
      z += sinDeg(s.dec);
    }
    final flat = sqrt(x * x + y * y);
    return (
      ra: (atan2(y, x) * 180 / pi + 360) % 360,
      dec: atan2(z, flat) * 180 / pi,
      distance: 0,
    );
  }

  /// Star positions as fractions of a square chart, north up and east left.
  List<({double x, double y})> get chart {
    final c = center;
    final flat = [
      for (final s in stars)
        () {
          final cosine =
              sinDeg(c.dec) * sinDeg(s.dec) +
              cosDeg(c.dec) * cosDeg(s.dec) * cosDeg(s.ra - c.ra);
          final k = 2 / (1 + cosine);
          return (
            x: -k * cosDeg(s.dec) * sinDeg(s.ra - c.ra),
            y:
                -k *
                (cosDeg(c.dec) * sinDeg(s.dec) -
                    sinDeg(c.dec) * cosDeg(s.dec) * cosDeg(s.ra - c.ra)),
          );
        }(),
    ];
    final xs = flat.map((p) => p.x);
    final ys = flat.map((p) => p.y);
    final left = xs.reduce(min), right = xs.reduce(max);
    final top = ys.reduce(min), bottom = ys.reduce(max);
    final span = max(max(right - left, bottom - top), 0.01);
    return [
      for (final p in flat)
        (
          x: 0.5 + (p.x - (left + right) / 2) / span * 0.74,
          y: 0.5 + (p.y - (top + bottom) / 2) / span * 0.74,
        ),
    ];
  }

  /// Star nearest to a tap at fractional ([x], [y]); null when too far away.
  Star? starAt(double x, double y, {double tolerance = 0.09}) {
    Star? best;
    var bestDistance = tolerance * tolerance;
    for (final (i, p) in chart.indexed) {
      final dx = p.x - x;
      final dy = p.y - y;
      final distance = dx * dx + dy * dy;
      if (distance <= bestDistance) {
        best = stars[i];
        bestDistance = distance;
      }
    }
    return best;
  }

  @override
  String get targetId => 'constellation:$id';
  @override
  String get title => name;
  @override
  String get subtitle => meaning;
  @override
  TargetKind get kind => TargetKind.constellation;
  @override
  double get riseAltitude => -0.567;
  @override
  Equatorial positionAt(DateTime time) => center;
  @override
  double magnitudeAt(DateTime time) => brightest.magnitude;

  @override
  List<Object?> get props => [id, name, meaning, season, story, stars, lines];
}

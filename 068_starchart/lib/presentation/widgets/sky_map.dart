import 'dart:math';

import 'package:starchart/core/core.dart';

import '../../domain/astronomy.dart';
import '../../domain/moon_phase.dart';
import '../../domain/sky.dart';
import '../../domain/target.dart';
import 'sky_map_painter.dart';

/// The whole visible sky in one circle: overhead in the middle, the horizon on
/// the rim, north up and east on the left, as when lying on your back.
class SkyMap extends StatelessWidget {
  const SkyMap({
    super.key,
    required this.sky,
    required this.time,
    required this.showLines,
    required this.showNames,
    required this.onSelect,
    this.selected,
  });

  final Sky sky;
  final DateTime time;
  final bool showLines;
  final bool showNames;
  final String? selected;
  final ValueChanged<SkyTarget?> onSelect;

  /// Stereographic projection of the local sky onto a unit disc.
  /// Null when more than [below] degrees under the horizon.
  static Offset? _project(Horizontal h, {double below = 0}) {
    if (h.altitude < -below) return null;
    final r = tan((90 - h.altitude) / 2 * pi / 180);
    return Offset(-r * sinDeg(h.azimuth), -r * cosDeg(h.azimuth));
  }

  List<SkyMark> _marks() => [
    for (final s in sky.stars)
      if (_project(sky.site.look(s.positionAt(time), time)) case final p?)
        SkyMark(
          s,
          p,
          Color(s.color.tint),
          (3.4 - s.magnitude * 0.6).clamp(1, 5),
        ),
    for (final planet in sky.planets)
      if (!planet.isEarth)
        if (planet.magnitudeAt(time) case final m when m < 6.5)
          if (_project(sky.site.look(planet.positionAt(time), time))
              case final p?)
            SkyMark(
              planet,
              p,
              Color(planet.color),
              (4.6 - m * 0.45).clamp(2.2, 6.5),
            ),
    if (_project(sky.site.look(moonPosition(time), time)) case final p?)
      SkyMark(Sky.moon, p, const Color(0xFFF1EDDF), 9),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final radius = box.biggest.shortestSide / 2 - 18;
      final center = box.biggest.center(Offset.zero);
      final marks = _marks();
      return GestureDetector(
        onTapUp: (d) {
          final at = (d.localPosition - center) / radius;
          SkyMark? best;
          var reach = 24 / radius;
          for (final m in marks) {
            final distance = (m.at - at).distance;
            if (distance < reach) {
              best = m;
              reach = distance;
            }
          }
          onSelect(best?.target);
        },
        child: CustomPaint(
          size: box.biggest,
          painter: SkyMapPainter(
            marks: marks,
            lines: showLines
                ? [
                    for (final c in sky.constellations)
                      for (final (a, b) in c.lines)
                        if ((
                              _project(
                                sky.site.look(
                                  c.stars[a].positionAt(time),
                                  time,
                                ),
                              ),
                              _project(
                                sky.site.look(
                                  c.stars[b].positionAt(time),
                                  time,
                                ),
                              ),
                            )
                            case (final Offset from, final Offset to))
                          (from, to),
                  ]
                : const [],
            names: showNames
                ? [
                    for (final c in sky.constellations)
                      if ([
                            for (final s in c.stars)
                              ?_project(
                                sky.site.look(s.positionAt(time), time),
                              ),
                          ]
                          case final up when up.length * 2 > c.stars.length)
                        (
                          c.name,
                          Offset(
                            up.map((p) => p.dx).reduce((a, b) => a + b) /
                                up.length,
                            up.map((p) => p.dy).reduce(max),
                          ),
                        ),
                  ]
                : const [],
            milkyWay: [
              for (var l = 0; l <= 360; l += 4)
                _project(
                  sky.site.look(milkyWayAt(l.toDouble()), time),
                  below: 12,
                ),
            ],
            sunAltitude: sky.site.look(sunPosition(time), time).altitude,
            moonFraction: MoonPhase(time).fraction,
            selected: selected,
            accent: context.colors.tertiary,
            label: context.text.labelSmall!,
          ),
        ),
      );
    },
  );
}

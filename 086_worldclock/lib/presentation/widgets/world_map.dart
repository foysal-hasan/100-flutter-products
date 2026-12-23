import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:worldclock/core/core.dart';

import '../../domain/city.dart';
import '../../domain/sun.dart';
import 'land_mask.dart';

/// Dotted world map with the night side dimmed and a pin per city.
class WorldMap extends StatelessWidget {
  const WorldMap({
    super.key,
    required this.utc,
    required this.cities,
    this.focus,
    this.onCityTap,
  });

  final DateTime utc;
  final List<City> cities;

  /// Highlighted city.
  final City? focus;
  final ValueChanged<City>? onCityTap;

  static const _north = 80.0;
  static const _south = -57.0;

  static Offset project(double latitude, double longitude, Size size) => Offset(
    (longitude + 180) / 360 * size.width,
    (_north - latitude) / (_north - _south) * size.height,
  );

  void _tap(Offset position, Size size) {
    City? nearest;
    var best = 28.0;
    for (final city in cities) {
      final distance =
          (project(city.latitude, city.longitude, size) - position).distance;
      if (distance < best) {
        best = distance;
        nearest = city;
      }
    }
    if (nearest != null) onCityTap!(nearest);
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 360 / (_north - _south) * 0.86,
    child: LayoutBuilder(
      builder: (context, box) => GestureDetector(
        onTapUp: onCityTap == null
            ? null
            : (details) => _tap(details.localPosition, box.biggest),
        child: Semantics(
          label: 'World map with day and night',
          child: CustomPaint(
            size: box.biggest,
            painter: _MapPainter(
              // One repaint a minute is enough for the terminator.
              minute: utc.millisecondsSinceEpoch ~/ 60000,
              cities: cities,
              focus: focus,
              accent: context.colors.tertiary,
            ),
          ),
        ),
      ),
    ),
  );
}

class _MapPainter extends CustomPainter {
  const _MapPainter({
    required this.minute,
    required this.cities,
    required this.focus,
    required this.accent,
  });

  final int minute;
  final List<City> cities;
  final City? focus;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final sun = SunPoint.at(
      DateTime.fromMillisecondsSinceEpoch(minute * 60000, isUtc: true),
    );
    final dot = size.width / 360 * landStep * 0.36;
    final day = <Offset>[];
    final dusk = <Offset>[];
    final night = <Offset>[];
    for (final (lat, lon) in landPoints) {
      final altitude = sun.altitudeAt(lat, lon) * 180 / math.pi;
      final list = altitude > 0
          ? day
          : altitude > -12
          ? dusk
          : night;
      list.add(WorldMap.project(lat, lon, size));
    }
    void dots(List<Offset> points, Color color) => canvas.drawPoints(
      ui.PointMode.points,
      points,
      Paint()
        ..color = color
        ..strokeWidth = dot * 2
        ..strokeCap = StrokeCap.round,
    );
    dots(night, const Color(0xFF3B4B63));
    dots(dusk, const Color(0xFF7D7F92));
    dots(day, const Color(0xFFFFD9B0));

    final overhead = WorldMap.project(sun.latitude, sun.longitude, size);
    canvas
      ..drawCircle(
        overhead,
        size.width * 0.035,
        Paint()..color = const Color(0x40FFB74D),
      )
      ..drawCircle(
        overhead,
        size.width * 0.014,
        Paint()..color = const Color(0xFFFFC46B),
      );

    for (final city in cities) {
      final at = WorldMap.project(city.latitude, city.longitude, size);
      final isFocus = city.id == focus?.id;
      if (isFocus) {
        canvas.drawCircle(
          at,
          9,
          Paint()..color = accent.withValues(alpha: 0.35),
        );
      }
      canvas
        ..drawCircle(at, isFocus ? 5 : 3.6, Paint()..color = Colors.white)
        ..drawCircle(at, isFocus ? 3.6 : 2.3, Paint()..color = accent);
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.minute != minute ||
      old.cities != cities ||
      old.focus != focus ||
      old.accent != accent;
}

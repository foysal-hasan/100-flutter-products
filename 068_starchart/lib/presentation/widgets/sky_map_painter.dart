import 'dart:math';

import 'package:starchart/core/core.dart';

import '../../domain/planet.dart';
import '../../domain/target.dart';

/// An object placed on the map.
class SkyMark {
  const SkyMark(this.target, this.at, this.color, this.radius);

  final SkyTarget target;
  final Offset at;
  final Color color;
  final double radius;
}

/// Paints the dome: sky glow, Milky Way, figures and objects.
class SkyMapPainter extends CustomPainter {
  const SkyMapPainter({
    required this.marks,
    required this.lines,
    required this.names,
    required this.milkyWay,
    required this.sunAltitude,
    required this.moonFraction,
    required this.selected,
    required this.accent,
    required this.label,
  });

  final List<SkyMark> marks;
  final List<(Offset, Offset)> lines;
  final List<(String, Offset)> names;
  final List<Offset?> milkyWay;
  final double sunAltitude;
  final double moonFraction;
  final String? selected;
  final Color accent;
  final TextStyle label;

  /// Draws centred text. Labels that would cover one in [taken] are skipped.
  void _text(
    Canvas canvas,
    String text,
    Offset at,
    Color color, {
    double size = 11,
    List<Rect>? taken,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: label.copyWith(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final box = Rect.fromCenter(
      center: at,
      width: painter.width,
      height: painter.height,
    );
    if (taken == null || !taken.any((r) => r.overlaps(box))) {
      taken?.add(box);
      painter.paint(canvas, box.topLeft);
    }
    painter.dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 18;
    Offset at(Offset p) => c + p * r;
    // 1 in full daylight, 0 in astronomical darkness.
    final daylight = ((sunAltitude + 18) / 18).clamp(0.0, 1.0);
    final disc = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(
              const Color(0xFF0A0B20),
              const Color(0xFF3B6FB5),
              daylight,
            )!,
            Color.lerp(
              const Color(0xFF23235A),
              const Color(0xFF9CC3EE),
              daylight,
            )!,
          ],
          stops: const [0.35, 1],
        ).createShader(disc),
    );
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white.withValues(alpha: 0.12);
    for (final altitude in [30, 60]) {
      canvas.drawCircle(c, r * tan((90 - altitude) / 2 * pi / 180), ring);
    }
    canvas
      ..drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = accent.withValues(alpha: 0.7),
      )
      ..save()
      ..clipPath(Path()..addOval(disc));
    if (daylight < 0.5) {
      final band = Path();
      var drawing = false;
      for (final p in milkyWay) {
        if (p == null) {
          drawing = false;
          continue;
        }
        final o = at(p);
        drawing ? band.lineTo(o.dx, o.dy) : band.moveTo(o.dx, o.dy);
        drawing = true;
      }
      for (final (width, alpha) in [(0.30, 0.07), (0.17, 0.08), (0.08, 0.08)]) {
        canvas.drawPath(
          band,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * width
            ..strokeJoin = StrokeJoin.round
            ..color = const Color(
              0xFFC9CEFF,
            ).withValues(alpha: alpha * (1 - daylight * 2))
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * width * 0.3),
        );
      }
    }
    final line = Paint()
      ..color = const Color(0xFFA5B4FC).withValues(alpha: 0.5)
      ..strokeWidth = 1.1;
    for (final (a, b) in lines) {
      canvas.drawLine(at(a), at(b), line);
    }
    canvas.restore();
    final taken = <Rect>[];
    for (final m in marks) {
      final p = at(m.at);
      final scale = r / 170;
      if (m.target.kind == TargetKind.moon) {
        canvas
          ..drawCircle(p, 9, Paint()..color = const Color(0xFF50526E))
          ..drawPath(moonShape(p, 9, moonFraction), Paint()..color = m.color);
      } else {
        final visible = m.target is Planet ? 1.0 : 1 - daylight * 0.75;
        canvas
          ..drawCircle(
            p,
            m.radius * scale * 2,
            Paint()..color = m.color.withValues(alpha: 0.18 * visible),
          )
          ..drawCircle(
            p,
            m.radius * scale,
            Paint()..color = m.color.withValues(alpha: visible),
          );
      }
      if (m.target is Planet || m.target.kind == TargetKind.moon) {
        _text(
          canvas,
          m.target.title,
          p + const Offset(0, 16),
          accent,
          taken: taken,
        );
      }
      if (m.target.targetId == selected) {
        canvas.drawCircle(
          p,
          m.radius * scale + 8,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = accent,
        );
      }
    }
    for (final (name, p) in names) {
      _text(
        canvas,
        name,
        at(p) + const Offset(0, 12),
        const Color(0xFFC7CEFF).withValues(alpha: 0.75),
        size: 9.5,
        taken: taken,
      );
    }
    for (final (name, dx, dy) in const [
      ('N', 0.0, -1.0),
      ('S', 0.0, 1.0),
      ('E', -1.0, 0.0),
      ('W', 1.0, 0.0),
    ]) {
      _text(canvas, name, c + Offset(dx, dy) * (r + 10), accent);
    }
  }

  @override
  bool shouldRepaint(SkyMapPainter old) => true;
}

/// Outline of the lit part of the Moon, seen from the northern hemisphere.
Path moonShape(Offset center, double r, double fraction) {
  final side = fraction < 0.5 ? 1 : -1;
  // Signed half-width of the shadow edge: positive while crescent.
  final edge = cos(2 * pi * fraction) * r;
  final path = Path();
  for (var i = 0; i <= 60; i++) {
    final a = -pi / 2 + pi * i / 60;
    final x = center.dx + side * cos(a) * r;
    final y = center.dy + sin(a) * r;
    i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
  }
  for (var i = 60; i >= 0; i--) {
    final a = -pi / 2 + pi * i / 60;
    path.lineTo(center.dx + side * cos(a) * edge, center.dy + sin(a) * r);
  }
  return path..close();
}

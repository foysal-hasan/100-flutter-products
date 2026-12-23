import 'package:meetcircle/core/core.dart';

import '../../domain/place.dart';

/// The demo city: harbour in the south-east, a canal, a lake, parks and
/// streets, with the user's home marked.
class CityPainter extends CustomPainter {
  const CityPainter({
    required this.home,
    required this.homeColor,
    required this.isDark,
  });

  final Area home;
  final Color homeColor;
  final bool isDark;

  static const _halfWidth = 4.4;
  static const _north = -5.2;
  static const _south = 5.6;

  /// Screen position of a point given in kilometres from the centre.
  static Offset toPixels(double x, double y, Size size) => Offset(
    (x + _halfWidth) / (_halfWidth * 2) * size.width,
    (y - _north) / (_south - _north) * size.height,
  );

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(double x, double y) => toPixels(x, y, size);
    final water = Paint()
      ..color = isDark ? const Color(0xFF16323D) : const Color(0xFFB9DDE6);
    final green = Paint()
      ..color = isDark ? const Color(0xFF21362A) : const Color(0xFFCFE5C4);
    Paint street(double width) => Paint()
      ..color = isDark ? const Color(0xFF3A322C) : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;

    canvas
      ..clipRect(Offset.zero & size)
      ..drawColor(
        isDark ? const Color(0xFF241D19) : const Color(0xFFF4E8DA),
        BlendMode.src,
      );
    final ridge = Path()
      ..moveTo(at(0.2, -5.4).dx, at(0.2, -5.4).dy)
      ..quadraticBezierTo(
        at(1.2, -2.9).dx,
        at(1.2, -2.9).dy,
        at(4.6, -3.2).dx,
        at(4.6, -3.2).dy,
      )
      ..lineTo(at(4.6, -5.4).dx, at(4.6, -5.4).dy)
      ..close();
    canvas
      ..drawPath(ridge, green)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromPoints(at(-2.3, -2.7), at(-0.7, -1.2)),
          const Radius.circular(18),
        ),
        green,
      )
      ..drawOval(Rect.fromPoints(at(-4.7, -4.4), at(-3.0, -2.2)), water);

    for (var i = -4; i <= 4; i++) {
      final v = i.toDouble();
      canvas
        ..drawLine(at(v, -5.4), at(v + 0.5, 5.8), street(i.isEven ? 6 : 3))
        ..drawLine(at(-4.6, v * 1.2), at(4.6, v * 1.2 + 0.4), street(4));
    }
    canvas
      ..drawLine(at(-4.6, 3.4), at(4.6, -2.2), street(11))
      ..drawLine(at(-3.4, -5.4), at(2.6, 5.8), street(9));

    final harbour = Path()
      ..moveTo(at(4.6, 1.2).dx, at(4.6, 1.2).dy)
      ..quadraticBezierTo(
        at(2.8, 3.2).dx,
        at(2.8, 3.2).dy,
        at(1.2, 5.8).dx,
        at(1.2, 5.8).dy,
      )
      ..lineTo(at(4.6, 5.8).dx, at(4.6, 5.8).dy)
      ..close();
    canvas
      ..drawPath(harbour, water)
      ..drawPath(
        Path()
          ..moveTo(at(-4.6, 0.1).dx, at(-4.6, 0.1).dy)
          ..quadraticBezierTo(
            at(-1.4, 1.2).dx,
            at(-1.4, 1.2).dy,
            at(-1.0, 5.8).dx,
            at(-1.0, 5.8).dy,
          ),
        Paint()
          ..color = water.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 13,
      );

    final center = at(home.x, home.y);
    canvas
      ..drawCircle(
        center,
        26,
        Paint()..color = homeColor.withValues(alpha: 0.18),
      )
      ..drawCircle(center, 9, Paint()..color = Colors.white)
      ..drawCircle(center, 6.5, Paint()..color = homeColor);
    for (final area in Area.values) {
      final label = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: area.label,
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isDark ? const Color(0xFFB9A898) : const Color(0xFF7A6351),
          ),
        ),
      )..layout();
      label
        ..paint(canvas, at(area.x, area.y) + Offset(-label.width / 2, 30))
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(CityPainter old) =>
      old.home != home || old.isDark != isDark;
}

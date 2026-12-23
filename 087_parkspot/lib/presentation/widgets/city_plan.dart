import 'dart:ui' as ui;

import 'package:parkspot/core/core.dart';

/// Painted street plan of the demo city, in metres.
class CityPlanPainter extends CustomPainter {
  const CityPlanPainter({required this.isDark});

  static const size = Size(1400, 1040);

  /// Where the driver is standing.
  static const user = Offset(600, 400);

  final bool isDark;

  static const _parks = [
    Rect.fromLTWH(150, 520, 190, 130),
    Rect.fromLTWH(520, 720, 120, 170),
    Rect.fromLTWH(930, 560, 110, 120),
    Rect.fromLTWH(420, 60, 150, 90),
  ];
  static const _verticals = [100.0, 250.0, 390.0, 540.0, 680.0, 800.0, 940.0];
  static const _horizontals = [110.0, 230.0, 390.0, 540.0, 690.0, 850.0, 960.0];

  @override
  void paint(Canvas canvas, Size box) {
    final land = isDark ? const Color(0xFF1B212C) : const Color(0xFFEDF0F4);
    final block = isDark ? const Color(0xFF252D3A) : const Color(0xFFDDE2EA);
    final road = isDark ? const Color(0xFF3A4454) : Colors.white;
    final park = isDark ? const Color(0xFF1F3B32) : const Color(0xFFCFE9D3);
    final water = isDark ? const Color(0xFF173A57) : const Color(0xFFB5DBF5);
    canvas
      ..save()
      ..scale(box.width / size.width, box.height / size.height)
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = land);

    _blocks(canvas, Paint()..color = block);
    final green = Paint()..color = park;
    for (final rect in _parks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(26)),
        green,
      );
    }
    _trees(canvas);

    Paint street(double width) => Paint()
      ..color = road
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    for (final (i, x) in _verticals.indexed) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + 30, size.height),
        street(i == 3 ? 24 : 13),
      );
    }
    for (final (i, y) in _horizontals.indexed) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y - 24),
        street(i == 3 ? 24 : 13),
      );
    }

    final river = Path()
      ..moveTo(1010, -40)
      ..cubicTo(960, 180, 900, 260, 1000, 400)
      ..cubicTo(1080, 520, 1160, 600, 1130, 720)
      ..cubicTo(1100, 860, 1250, 940, 1280, 1100);
    canvas
      ..drawPath(
        river,
        Paint()
          ..color = water
          ..style = PaintingStyle.stroke
          ..strokeWidth = 86,
      )
      // Bridges.
      ..drawLine(const Offset(900, 212), const Offset(1080, 208), street(16))
      ..drawLine(const Offset(980, 520), const Offset(1200, 514), street(24))
      ..drawLine(const Offset(1040, 836), const Offset(1300, 832), street(16));

    // Ring road.
    canvas.drawPath(
      Path()
        ..moveTo(-20, 330)
        ..cubicTo(260, 380, 380, 120, 760, 60)
        ..cubicTo(1060, 20, 1300, 160, 1420, 300),
      street(26)..color = isDark ? const Color(0xFF5B5330) : _ringRoad,
    );
    _label(canvas, 'RIVER WEND', const Offset(1035, 610), 1.15, water);
    _label(canvas, 'LINDEN STREET', const Offset(250, 520), -0.02, road);
    _label(canvas, 'STADIUM WAY', const Offset(560, 935), -0.02, road);
    canvas.restore();
  }

  static const _ringRoad = Color(0xFFFFE7A3);

  void _blocks(Canvas canvas, Paint paint) {
    for (var row = 0; row < 9; row++) {
      for (var column = 0; column < 12; column++) {
        // A fixed pattern of gaps keeps the plan irregular but stable.
        final seed = (row * 7 + column * 13) % 11;
        if (seed == 4) continue;
        final rect = Rect.fromLTWH(
          column * 118.0 + 16 + seed,
          row * 118 + 16 + seed * 1.5,
          62 + seed * 3.4,
          54 + (11 - seed) * 3.4,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(9)),
          paint,
        );
      }
    }
  }

  void _trees(Canvas canvas) {
    final paint = Paint()
      ..color = isDark ? const Color(0xFF2A5244) : const Color(0xFFA9D6B1);
    for (final rect in _parks) {
      for (var i = 0; i < 7; i++) {
        canvas.drawCircle(
          Offset(
            rect.left + 20 + (i * 53) % (rect.width - 36),
            rect.top + 20 + (i * 37) % (rect.height - 36),
          ),
          9.0 + i % 3 * 3,
          paint,
        );
      }
    }
  }

  void _label(
    Canvas canvas,
    String text,
    Offset at,
    double angle,
    Color background,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: BrandFont.plusJakartaSans.family,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
          color: isDark ? const Color(0xFF91A0B5) : const Color(0xFF6B7A90),
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(angle);
    painter.paint(canvas, Offset(0, -painter.height / 2));
    canvas.restore();
    painter.dispose();
  }

  @override
  bool shouldRepaint(CityPlanPainter old) => old.isDark != isDark;
}

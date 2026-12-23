import 'dart:math' as math;

import 'package:tuneloft/core/core.dart';

/// Draws an album sleeve from a named motif in tones of one colour, laid out in
/// a unit square.
class SleevePainter extends CustomPainter {
  const SleevePainter({required this.motif, required this.color});

  final String motif;
  final Color color;

  Paint _fill(double lightness, [double hueShift = 0]) => Paint()
    ..color = HSLColor.fromColor(color)
        .withHue((HSLColor.fromColor(color).hue + hueShift) % 360)
        .withLightness(lightness)
        .toColor();

  Paint _line(double lightness, double width, [double hueShift = 0]) =>
      _fill(lightness, hueShift)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width;

  static const _unit = Rect.fromLTRB(0, 0, 1, 1);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..save()
      ..scale(size.width, size.height);
    switch (motif) {
      case 'moons':
        _moons(canvas);
      case 'bloom':
        _bloom(canvas);
      case 'window':
        _window(canvas);
      case 'birch':
        _birch(canvas);
      case 'rays':
        _rays(canvas);
      case 'glitch':
        _glitch(canvas);
      case 'waves':
        _waves(canvas);
      case 'pier':
        _pier(canvas);
      default:
        _rings(canvas);
    }
    canvas.restore();
  }

  void _moons(Canvas c) {
    c.drawRect(_unit, _fill(.2));
    for (var row = 0; row < 3; row++) {
      for (var i = 0; i < 3; i++) {
        final center = Offset(.2 + i * .3, .2 + row * .3);
        final phase = (row * 3 + i) / 8 * 2 - 1;
        c
          ..save()
          ..clipPath(
            Path()..addOval(Rect.fromCircle(center: center, radius: .12)),
          )
          ..drawCircle(center, .12, _fill(.88, 190))
          ..drawCircle(center.translate(phase * .24, 0), .12, _fill(.3))
          ..restore();
      }
    }
  }

  void _bloom(Canvas c) {
    c.drawRect(_unit, _fill(.86, 8));
    for (var i = 0; i < 8; i++) {
      c
        ..save()
        ..translate(.5, .42)
        ..rotate(i * math.pi / 4)
        ..drawOval(
          const Rect.fromLTRB(-.085, -.36, .085, -.06),
          _fill(i.isEven ? .5 : .62),
        )
        ..restore();
    }
    c
      ..drawCircle(const Offset(.5, .42), .085, _fill(.22))
      ..drawRect(const Rect.fromLTRB(.485, .62, .515, .86), _fill(.3, 100))
      ..drawRect(const Rect.fromLTRB(0, .84, 1, 1), _fill(.4))
      ..drawRect(const Rect.fromLTRB(0, .84, .47, .87), _fill(.3))
      ..drawRect(const Rect.fromLTRB(.53, .84, 1, .87), _fill(.3));
  }

  void _window(Canvas c) {
    c.drawRect(_unit, _fill(.16));
    c
      ..drawPath(
        Path()
          ..moveTo(.28, .72)
          ..lineTo(.72, .72)
          ..lineTo(.94, 1)
          ..lineTo(.06, 1)
          ..close(),
        _fill(.34),
      )
      ..drawRRect(
        RRect.fromRectAndCorners(
          const Rect.fromLTRB(.28, .2, .72, .72),
          topLeft: const Radius.circular(.22),
          topRight: const Radius.circular(.22),
        ),
        _fill(.72, 120),
      )
      ..drawRect(const Rect.fromLTRB(.485, .2, .515, .72), _fill(.16))
      ..drawRect(const Rect.fromLTRB(.28, .46, .72, .49), _fill(.16));
    for (var i = 0; i < 3; i++) {
      c.drawOval(
        Rect.fromLTWH(.32 + i * .125, .64, .11, .075),
        _fill(.42, 100),
      );
    }
  }

  void _birch(Canvas c) {
    c
      ..drawRect(_unit, _fill(.78))
      ..drawCircle(const Offset(.7, .3), .14, _fill(.94, 200));
    for (final (x, width) in [
      (.1, .1),
      (.3, .07),
      (.46, .13),
      (.72, .08),
      (.88, .11),
    ]) {
      c.drawRect(Rect.fromLTWH(x, 0, width, 1), _fill(.96));
      for (var i = 0; i < 6; i++) {
        final y = .06 + i * .17 + x * .1;
        c.drawRect(
          Rect.fromLTWH(i.isEven ? x : x + width * .45, y, width * .55, .018),
          _fill(.18),
        );
      }
    }
    c.drawRect(const Rect.fromLTRB(0, .9, 1, 1), _fill(.3));
  }

  void _rays(Canvas c) {
    c.drawRect(_unit, _fill(.56));
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      const reach = 1.2;
      c.drawPath(
        Path()
          ..moveTo(.5, .62)
          ..lineTo(.5 + math.cos(a) * reach, .62 + math.sin(a) * reach)
          ..lineTo(
            .5 + math.cos(a + .26) * reach,
            .62 + math.sin(a + .26) * reach,
          )
          ..close(),
        _fill(.7, 10),
      );
    }
    c
      ..drawCircle(const Offset(.5, .62), .26, _fill(.46, -26))
      ..drawCircle(const Offset(.5, .62), .17, _fill(.92))
      ..drawRect(const Rect.fromLTRB(0, .72, 1, 1), _fill(.24, -20));
  }

  void _glitch(Canvas c) {
    c.drawRect(_unit, _fill(.12));
    for (var i = 0; i < 17; i++) {
      final width = .16 + (i * 37 % 11) / 11 * .5;
      final x = .08 + (i * 53 % 13) / 13 * .3;
      final paint = i % 5 == 0
          ? _fill(.7, 180)
          : _fill(.4 + i % 4 * .1, i % 3 * 12.0);
      c.drawRect(Rect.fromLTWH(x, .1 + i * .048, width, .032), paint);
    }
    c.drawCircle(const Offset(.68, .4), .15, _fill(.88));
    for (var i = 0; i < 3; i++) {
      c.drawRect(
        Rect.fromLTWH(.5 + i * .04, .31 + i * .07, .34, .022),
        _fill(.12),
      );
    }
  }

  void _waves(Canvas c) {
    c.drawRect(_unit, _fill(.14));
    for (var i = 0; i < 11; i++) {
      final path = Path();
      final base = .16 + i * .07;
      for (var x = 0; x <= 40; x++) {
        final t = x / 40;
        final swell = math.exp(-math.pow((t - .5) * 4.2, 2));
        final y =
            base -
            swell * .11 * (1 + math.sin(t * 22 + i * 1.7)) * (.5 + i % 3 * .3);
        x == 0 ? path.moveTo(t, y) : path.lineTo(t, y);
      }
      c.drawPath(path, _line(.4 + i * .05, .009));
    }
  }

  void _pier(Canvas c) {
    c
      ..drawRect(_unit, _fill(.82))
      ..drawCircle(const Offset(.5, .5), .2, _fill(.66, 170))
      ..drawRect(const Rect.fromLTRB(0, .5, 1, 1), _fill(.4))
      ..drawPath(
        Path()
          ..moveTo(.47, .5)
          ..lineTo(.53, .5)
          ..lineTo(.86, 1)
          ..lineTo(.14, 1)
          ..close(),
        _fill(.92),
      );
    for (var i = 1; i < 7; i++) {
      final t = math.pow(i / 7, 1.7).toDouble();
      final y = .5 + t * .5;
      c.drawLine(
        Offset(.47 - t * .33, y),
        Offset(.53 + t * .33, y),
        _line(.5, .006 + t * .01),
      );
    }
  }

  void _rings(Canvas c) {
    c.drawRect(_unit, _fill(.88));
    for (var i = 5; i >= 1; i--) {
      c.drawCircle(
        const Offset(.5, .5),
        i * .085,
        i.isEven ? _fill(.5) : _fill(.22),
      );
    }
    c.drawCircle(const Offset(.5, .5), .03, _fill(.94));
  }

  @override
  bool shouldRepaint(SleevePainter old) =>
      old.motif != motif || old.color != color;
}

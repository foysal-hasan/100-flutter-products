import 'dart:math' as math;

import 'package:podwave/core/core.dart';

/// Draws a show cover from a named motif in tones of one colour. Everything is
/// laid out in a unit square and scaled to the available size.
class CoverPainter extends CustomPainter {
  const CoverPainter({required this.motif, required this.color});

  final String motif;
  final Color color;

  Color _tone(double lightness, [double hueShift = 0]) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withHue((hsl.hue + hueShift) % 360)
        .withLightness(lightness)
        .toColor();
  }

  Paint _fill(double lightness, [double hueShift = 0]) =>
      Paint()..color = _tone(lightness, hueShift);

  Paint _line(double lightness, double width, [double hueShift = 0]) => Paint()
    ..color = _tone(lightness, hueShift)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(
        Offset.zero & size,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_tone(.3), _tone(.46, 14)],
          ).createShader(Offset.zero & size),
      )
      ..save()
      ..scale(size.width, size.height);
    switch (motif) {
      case 'streets':
        _streets(canvas);
      case 'orbits':
        _orbits(canvas);
      case 'steps':
        _steps(canvas);
      case 'harbour':
        _harbour(canvas);
      case 'bowl':
        _bowl(canvas);
      case 'pitch':
        _pitch(canvas);
      case 'blocks':
        _blocks(canvas);
      case 'moon':
        _moon(canvas);
      case 'shelf':
        _shelf(canvas);
      case 'hills':
        _hills(canvas);
      default:
        _waves(canvas);
    }
    canvas.restore();
  }

  void _streets(Canvas c) {
    for (var i = 0; i < 6; i++) {
      final x = -.02 + i * .18;
      final top = .5 + (i * 37 % 5) * .045;
      c.drawRect(Rect.fromLTRB(x, top, x + .16, 1), _fill(.2 + i % 3 * .06));
      for (var row = 0; row < 3; row++) {
        for (var column = 0; column < 2; column++) {
          final isLit = (i + row * 2 + column) % 3 == 0;
          c.drawRect(
            Rect.fromLTWH(
              x + .03 + column * .06,
              top + .05 + row * .1,
              .035,
              .05,
            ),
            isLit ? _fill(.8, 150) : _fill(.36),
          );
        }
      }
    }
    c.drawPath(
      Path()
        ..moveTo(.42, 1)
        ..lineTo(.5, .74)
        ..lineTo(.56, .74)
        ..lineTo(.72, 1)
        ..close(),
      _fill(.78, 24),
    );
  }

  void _orbits(Canvas c) {
    const center = Offset(.56, .68);
    c.drawCircle(center, .13, _fill(.86, -120));
    for (var i = 0; i < 3; i++) {
      c
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(i * math.pi / 3 + .3)
        ..drawOval(
          Rect.fromCenter(center: Offset.zero, width: .66, height: .22),
          _line(.74, .014),
        )
        ..drawCircle(Offset(i.isEven ? .33 : -.33, 0), .036, _fill(.9))
        ..restore();
    }
  }

  void _steps(Canvas c) {
    for (var i = 0; i < 5; i++) {
      c.drawRect(
        Rect.fromLTRB(.12 + i * .17, .86 - i * .1, .3 + i * .17, 1),
        _fill(.3 + i * .1),
      );
    }
    c.drawCircle(const Offset(.86, .36), .075, _fill(.9, 12));
  }

  void _harbour(Canvas c) {
    c.drawPath(
      Path()
        ..moveTo(.68, .43)
        ..lineTo(-.1, .3)
        ..lineTo(-.1, .62)
        ..close(),
      Paint()..color = _tone(.86, 50).withValues(alpha: .35),
    );
    c.drawPath(
      Path()
        ..moveTo(.62, .84)
        ..lineTo(.655, .47)
        ..lineTo(.745, .47)
        ..lineTo(.78, .84)
        ..close(),
      _fill(.9),
    );
    c
      ..drawRect(const Rect.fromLTRB(.64, .58, .76, .67), _fill(.36))
      ..drawRect(const Rect.fromLTRB(.65, .39, .75, .48), _fill(.8, 50))
      ..drawRect(const Rect.fromLTRB(.63, .36, .77, .4), _fill(.2))
      ..drawRect(const Rect.fromLTRB(0, .84, 1, 1), _fill(.16));
    for (var i = 0; i < 5; i++) {
      c.drawLine(
        Offset(.06 + i * .2, .9 + i % 2 * .04),
        Offset(.16 + i * .2, .9 + i % 2 * .04),
        _line(.4, .012),
      );
    }
  }

  void _bowl(Canvas c) {
    for (var i = 0; i < 3; i++) {
      final x = .36 + i * .14;
      c.drawPath(
        Path()
          ..moveTo(x, .55)
          ..cubicTo(x - .08, .49, x + .08, .43, x, .36),
        _line(.84, .02),
      );
    }
    c
      ..drawArc(
        const Rect.fromLTRB(.17, .28, .83, .96),
        0,
        math.pi,
        true,
        _fill(.92),
      )
      ..drawRect(const Rect.fromLTRB(.14, .6, .86, .655), _fill(.24))
      ..drawRect(const Rect.fromLTRB(.39, .92, .61, .97), _fill(.24));
  }

  void _pitch(Canvas c) {
    final line = _line(.82, .014);
    c
      ..drawRect(const Rect.fromLTRB(.1, .5, .9, 1.1), line)
      ..drawRect(const Rect.fromLTRB(.3, .5, .7, .68), line)
      ..drawArc(const Rect.fromLTRB(.36, .56, .64, .8), 0, math.pi, false, line)
      ..drawCircle(const Offset(.66, .86), .065, _fill(.94));
  }

  void _blocks(Canvas c) {
    for (var row = 0; row < 4; row++) {
      var x = .1;
      for (var i = 0; i < 4 - row % 2; i++) {
        final width = .12 + (row * 5 + i * 3) % 4 * .055;
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + row % 3 * .06, .44 + row * .13, width, .08),
            const Radius.circular(.04),
          ),
          (row + i) % 3 == 0 ? _fill(.82, 160) : _fill(.62 + i * .06),
        );
        x += width + .04;
      }
    }
  }

  void _moon(Canvas c) {
    c
      ..drawCircle(const Offset(.66, .56), .19, _fill(.88, 170))
      ..drawCircle(const Offset(.58, .5), .17, _fill(.38, 8));
    for (var i = 0; i < 3; i++) {
      final path = Path()..moveTo(0, 1);
      for (var x = 0; x <= 20; x++) {
        path.lineTo(
          x / 20,
          .78 + i * .08 + .025 * math.sin(x / 20 * math.pi * 3 + i * 1.7),
        );
      }
      c.drawPath(
        path
          ..lineTo(1, 1)
          ..close(),
        _fill(.32 - i * .07),
      );
    }
  }

  void _shelf(Canvas c) {
    var x = .1;
    for (var i = 0; i < 8; i++) {
      final width = .07 + i * 7 % 4 * .014;
      final top = .47 + i * 5 % 4 * .04;
      c.drawRect(
        Rect.fromLTRB(x, top, x + width, .88),
        i % 3 == 1 ? _fill(.84, 60) : _fill(.5 + i % 4 * .09),
      );
      x += width + .012;
    }
    c.drawRect(const Rect.fromLTRB(.04, .88, .96, .92), _fill(.18));
  }

  void _hills(Canvas c) {
    c
      ..drawCircle(const Offset(.74, .48), .12, _fill(.86, -30))
      ..drawOval(const Rect.fromLTRB(-.4, .64, .8, 1.5), _fill(.36))
      ..drawOval(const Rect.fromLTRB(.3, .72, 1.5, 1.5), _fill(.24));
    for (final (x, y) in [(.24, .5), (.38, .43), (.46, .55)]) {
      c.drawPath(
        Path()
          ..moveTo(x - .05, y)
          ..quadraticBezierTo(x - .02, y - .045, x, y)
          ..quadraticBezierTo(x + .02, y - .045, x + .05, y),
        _line(.94, .014),
      );
    }
  }

  void _waves(Canvas c) {
    for (var i = 0; i < 9; i++) {
      final height = .1 + (i * 7 % 5) * .08;
      c.drawLine(
        Offset(.14 + i * .09, .65 - height / 2),
        Offset(.14 + i * .09, .65 + height / 2),
        _line(.86, .036),
      );
    }
  }

  @override
  bool shouldRepaint(CoverPainter old) =>
      old.motif != motif || old.color != color;
}

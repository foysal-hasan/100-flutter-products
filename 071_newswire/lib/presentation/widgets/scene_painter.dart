import 'dart:math' as math;

import 'package:newswire/core/core.dart';

import '../../domain/article.dart';

/// Draws one halftone scene per news section.
class ScenePainter extends CustomPainter {
  ScenePainter(this.category, this.seed, this.color);

  final NewsCategory category;
  final int seed;
  final Color color;

  Color _tone(double lightness) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withSaturation(math.min(hsl.saturation, .5))
        .withLightness(lightness)
        .toColor();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed * 131 + category.index);
    final rect = Offset.zero & size;
    final w = size.width;
    final h = size.height;
    canvas
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_tone(.86), _tone(.68)],
          ).createShader(rect),
      );
    final dark = Paint()..color = _tone(.22);
    final mid = Paint()..color = _tone(.42);
    final light = Paint()..color = _tone(.94);
    _halftone(canvas, size);
    canvas.drawCircle(
      Offset(w * (.2 + random.nextDouble() * .6), h * .34),
      size.shortestSide * .2,
      light,
    );
    switch (category) {
      case NewsCategory.world:
        _skyline(canvas, size, random, mid, dark);
      case NewsCategory.business:
        _bars(canvas, size, random, mid, dark);
      case NewsCategory.science:
        _waves(canvas, size, random, mid, dark, light);
      case NewsCategory.technology:
        _mast(canvas, size, random, mid, dark);
      case NewsCategory.culture:
        _stage(canvas, size, random, mid, dark, light);
      case NewsCategory.sport:
        _hills(canvas, size, random, mid, dark, light);
    }
  }

  void _halftone(Canvas canvas, Size size) {
    final step = math.max(5.0, size.shortestSide / 26);
    final paint = Paint()..color = _tone(.5).withValues(alpha: .28);
    for (var y = 0.0; y < size.height; y += step) {
      final offset = (y ~/ step).isEven ? 0.0 : step / 2;
      final radius = step * .38 * (1 - y / size.height).clamp(.08, 1.0);
      for (var x = offset; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  void _skyline(Canvas c, Size s, math.Random r, Paint mid, Paint dark) {
    for (final (paint, base, tall) in [(mid, .74, .42), (dark, .82, .3)]) {
      var x = -4.0;
      while (x < s.width) {
        final width = s.width * (.06 + r.nextDouble() * .09);
        final top = s.height * (base - tall * (.25 + r.nextDouble() * .75));
        c.drawRect(Rect.fromLTRB(x, top, x + width, s.height), paint);
        if (r.nextInt(3) == 0) {
          c.drawPath(
            Path()
              ..moveTo(x, top)
              ..lineTo(x + width / 2, top - width * .8)
              ..lineTo(x + width, top)
              ..close(),
            paint,
          );
        }
        x += width + s.width * .012;
      }
    }
    final water = Paint()..color = _tone(.34);
    c.drawRect(
      Rect.fromLTWH(0, s.height * .84, s.width, s.height * .16),
      water,
    );
    final glint = Paint()
      ..color = _tone(.8).withValues(alpha: .6)
      ..strokeWidth = math.max(1, s.height * .008);
    for (var i = 0; i < 9; i++) {
      final x = r.nextDouble() * s.width;
      final y = s.height * (.87 + r.nextDouble() * .11);
      c.drawLine(Offset(x, y), Offset(x + s.width * .07, y), glint);
    }
  }

  void _bars(Canvas c, Size s, math.Random r, Paint mid, Paint dark) {
    final line = Path();
    for (var i = 0; i < 7; i++) {
      final left = s.width * (.06 + i * .13);
      final top = s.height * (.8 - i * .055 - r.nextDouble() * .16);
      c.drawRect(
        Rect.fromLTRB(left, top, left + s.width * .085, s.height),
        i.isEven ? mid : dark,
      );
      final point = Offset(left + s.width * .04, top - s.height * .1);
      i == 0
          ? line.moveTo(point.dx, point.dy)
          : line.lineTo(point.dx, point.dy);
      c.drawCircle(point, s.shortestSide * .022, dark);
    }
    c.drawPath(
      line,
      Paint()
        ..color = dark.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.5, s.shortestSide * .014),
    );
  }

  void _waves(
    Canvas c,
    Size s,
    math.Random r,
    Paint mid,
    Paint dark,
    Paint light,
  ) {
    final phase = r.nextDouble() * math.pi;
    for (var layer = 0; layer < 4; layer++) {
      final path = Path()..moveTo(0, s.height);
      for (var i = 0; i <= 24; i++) {
        final t = i / 24;
        path.lineTo(
          s.width * t,
          s.height *
              (.52 +
                  layer * .12 +
                  .05 * math.sin(t * math.pi * (3 + layer) + phase + layer)),
        );
      }
      path
        ..lineTo(s.width, s.height)
        ..close();
      c.drawPath(path, Paint()..color = _tone(.58 - layer * .12));
    }
    for (var i = 0; i < 14; i++) {
      c.drawCircle(
        Offset(
          r.nextDouble() * s.width,
          s.height * (.62 + r.nextDouble() * .34),
        ),
        s.shortestSide * (.008 + r.nextDouble() * .022),
        Paint()..color = light.color.withValues(alpha: .75),
      );
    }
  }

  void _mast(Canvas c, Size s, math.Random r, Paint mid, Paint dark) {
    _ridge(c, s, .7, r, mid);
    _ridge(c, s, .82, r, dark);
    final x = s.width * (.3 + r.nextDouble() * .4);
    final top = s.height * .26;
    final stroke = Paint()
      ..color = dark.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, s.shortestSide * .016);
    final half = s.shortestSide * .07;
    c
      ..drawLine(Offset(x, top), Offset(x - half, s.height * .85), stroke)
      ..drawLine(Offset(x, top), Offset(x + half, s.height * .85), stroke);
    for (var i = 1; i < 6; i++) {
      final y = top + (s.height * .6) * i / 6;
      final reach = half * i / 6;
      c.drawLine(Offset(x - reach, y), Offset(x + reach, y), stroke);
    }
    for (var i = 1; i <= 3; i++) {
      final arc = Rect.fromCircle(
        center: Offset(x, top),
        radius: s.shortestSide * .085 * i,
      );
      c
        ..drawArc(arc, -.7, 1.4, false, stroke)
        ..drawArc(arc, math.pi - .7, 1.4, false, stroke);
    }
  }

  void _stage(
    Canvas c,
    Size s,
    math.Random r,
    Paint mid,
    Paint dark,
    Paint light,
  ) {
    c.drawRect(Rect.fromLTWH(0, s.height * .8, s.width, s.height * .2), dark);
    c.drawPath(
      Path()
        ..moveTo(s.width * .5, 0)
        ..lineTo(s.width * .28, s.height * .84)
        ..lineTo(s.width * .72, s.height * .84)
        ..close(),
      Paint()..color = light.color.withValues(alpha: .45),
    );
    for (final side in [0, 1]) {
      for (var i = 0; i < 4; i++) {
        final x = side == 0
            ? s.width * i * .075
            : s.width * (1 - i * .075) - s.width * .085;
        c.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(x, 0, s.width * .085, s.height * (.94 - i * .1)),
            bottomLeft: Radius.circular(s.width * .04),
            bottomRight: Radius.circular(s.width * .04),
          ),
          i.isEven ? mid : dark,
        );
      }
    }
    final figure = Offset(
      s.width * (.46 + r.nextDouble() * .08),
      s.height * .6,
    );
    c
      ..drawCircle(figure, s.shortestSide * .045, dark)
      ..drawPath(
        Path()
          ..moveTo(figure.dx, figure.dy + s.shortestSide * .03)
          ..lineTo(figure.dx - s.shortestSide * .09, s.height * .84)
          ..lineTo(figure.dx + s.shortestSide * .09, s.height * .84)
          ..close(),
        dark,
      );
  }

  void _hills(
    Canvas c,
    Size s,
    math.Random r,
    Paint mid,
    Paint dark,
    Paint light,
  ) {
    _ridge(c, s, .56, r, Paint()..color = _tone(.55));
    _ridge(c, s, .7, r, mid);
    final ground = Rect.fromLTWH(0, s.height * .78, s.width, s.height * .22);
    c.drawRect(ground, dark);
    final lane = Paint()
      ..color = light.color.withValues(alpha: .8)
      ..strokeWidth = math.max(1, s.shortestSide * .01);
    final vanish = Offset(
      s.width * (.35 + r.nextDouble() * .3),
      s.height * .66,
    );
    for (var i = -1; i < 7; i++) {
      final end = Offset(s.width * i / 5, s.height);
      c.drawLine(Offset.lerp(vanish, end, .36)!, end, lane);
    }
  }

  void _ridge(Canvas c, Size s, double base, math.Random r, Paint paint) {
    final path = Path()..moveTo(0, s.height);
    for (var i = 0; i <= 6; i++) {
      path.lineTo(
        s.width * i / 6,
        s.height * (base + (r.nextDouble() - .5) * .22),
      );
    }
    c.drawPath(
      path
        ..lineTo(s.width, s.height)
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(ScenePainter old) =>
      old.category != category || old.seed != seed || old.color != color;
}

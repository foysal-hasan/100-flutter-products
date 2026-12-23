import 'dart:math' as math;

import 'package:showtime/core/core.dart';

import 'poster_ink.dart';

/// Two skylines, one hanging upside down over the other.
void paintCity(Canvas canvas, Size size, PosterInk ink) {
  final random = math.Random(4);
  void skyline(Color color, double tallest, {required bool isFlipped}) {
    var x = -0.02;
    while (x < 1) {
      final w = 0.07 + random.nextDouble() * 0.09;
      final h = tallest * (0.45 + random.nextDouble() * 0.55);
      final top = isFlipped ? 0.0 : 1 - h;
      canvas.drawRect(
        Rect.fromLTWH(
          x * size.width,
          top * size.height,
          w * size.width + 1,
          h * size.height,
        ),
        inkFill(color),
      );
      for (var i = 0; i < 6; i++) {
        final wy = isFlipped ? h * (0.3 + i * 0.11) : 1 - h * (0.9 - i * 0.11);
        if (random.nextDouble() < 0.45) continue;
        canvas.drawRect(
          Rect.fromLTWH(
            (x + w * (random.nextBool() ? 0.25 : 0.6)) * size.width,
            wy * size.height,
            w * 0.16 * size.width,
            size.height * 0.012,
          ),
          inkFill(ink.pale.withValues(alpha: 0.8)),
        );
      }
      x += w;
    }
  }

  canvas.drawCircle(
    Offset(size.width * 0.5, size.height * 0.5),
    size.width * 0.22,
    inkFill(ink.pale),
  );
  skyline(ink.mid, 0.4, isFlipped: true);
  skyline(ink.shade, 0.44, isFlipped: false);
}

/// Mountain inn under a hanging lantern.
void paintLantern(Canvas canvas, Size size, PosterInk ink) {
  final centre = Offset(size.width * 0.5, size.height * 0.34);
  final r = size.width * 0.13;
  for (var i = 5; i > 0; i--) {
    canvas.drawCircle(
      centre,
      r * (1 + i * 0.6),
      inkFill(ink.pale.withValues(alpha: 0.09)),
    );
  }
  inkShape(canvas, size, ink.mid, [
    (0, .78),
    (.22, .52),
    (.38, .68),
    (.62, .46),
    (.84, .7),
    (1, .58),
    (1, 1),
    (0, 1),
  ]);
  inkShape(canvas, size, ink.pale.withValues(alpha: 0.7), [
    (.62, .46),
    (.69, .535),
    (.63, .525),
    (.58, .55),
    (.555, .52),
  ]);
  inkShape(canvas, size, ink.shade, [
    (0, .86),
    (.3, .76),
    (.6, .84),
    (1, .74),
    (1, 1),
    (0, 1),
  ]);
  canvas
    ..drawLine(
      Offset(centre.dx, 0),
      centre,
      inkLine(ink.shade, size.width * .012),
    )
    ..drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: centre, width: r * 1.5, height: r * 2),
        Radius.circular(r * .5),
      ),
      inkFill(ink.pale),
    )
    ..drawRect(
      Rect.fromCenter(
        center: centre.translate(0, -r),
        width: r * 1.7,
        height: r * .3,
      ),
      inkFill(ink.shade),
    )
    ..drawRect(
      Rect.fromCenter(
        center: centre.translate(0, r),
        width: r * 1.7,
        height: r * .3,
      ),
      inkFill(ink.shade),
    );
}

/// Tracks racing to a red signal.
void paintRail(Canvas canvas, Size size, PosterInk ink) {
  final vanish = Offset(size.width * 0.5, size.height * 0.4);
  for (var i = 0; i < 18; i++) {
    final a = i / 18 * math.pi * 2;
    canvas.drawLine(
      vanish + Offset(math.cos(a), math.sin(a)) * size.width * 0.18,
      vanish + Offset(math.cos(a), math.sin(a)) * size.height,
      inkLine(ink.pale.withValues(alpha: 0.13), size.width * 0.02),
    );
  }
  inkShape(canvas, size, ink.shade, [
    (.44, .44),
    (.56, .44),
    (1.2, 1),
    (-.2, 1),
  ]);
  for (var i = 1; i < 9; i++) {
    final t = math.pow(i / 8, 2.2).toDouble();
    final y = size.height * (0.44 + 0.56 * t);
    final half = size.width * (0.05 + 0.6 * t);
    canvas.drawLine(
      Offset(size.width * .5 - half, y),
      Offset(size.width * .5 + half, y),
      inkLine(ink.base, size.height * (0.004 + 0.022 * t)),
    );
  }
  for (final side in [-1, 1]) {
    canvas.drawLine(
      Offset(size.width * (.5 + .035 * side), size.height * .44),
      Offset(size.width * (.5 + .48 * side), size.height),
      inkLine(ink.pale, size.width * .018),
    );
  }
  canvas
    ..drawCircle(vanish, size.width * 0.17, inkFill(ink.shade))
    ..drawCircle(vanish, size.width * 0.1, inkFill(ink.pale));
}

/// Bolt over dunes.
void paintStorm(Canvas canvas, Size size, PosterInk ink) {
  for (var i = 0; i < 6; i++) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          size.width * (i * .2),
          size.height * (.1 + (i % 2) * .05),
        ),
        width: size.width * .52,
        height: size.height * .17,
      ),
      inkFill(i.isEven ? ink.mid : ink.shade),
    );
  }
  inkShape(canvas, size, ink.pale, [
    (.56, .17),
    (.36, .47),
    (.5, .47),
    (.4, .74),
    (.7, .39),
    (.55, .39),
    (.68, .17),
  ]);
  for (final (i, y) in [.7, .78, .87].indexed) {
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * (y + (i.isEven ? .05 : 0)))
        ..quadraticBezierTo(
          size.width * (.3 + i * .2),
          size.height * (y - .09),
          size.width,
          size.height * (y + (i.isEven ? 0 : .06)),
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      inkFill([ink.base, ink.mid, ink.shade][i]),
    );
  }
}

/// Contour map of an island with a dashed flight path.
void paintIsland(Canvas canvas, Size size, PosterInk ink) {
  Path contour(double scale) {
    final path = Path();
    for (var i = 0; i <= 48; i++) {
      final a = i / 48 * math.pi * 2;
      final r =
          size.width *
          scale *
          (1 + .2 * math.sin(a * 3 + 1) + .1 * math.cos(a * 5));
      final p = Offset(
        size.width * .5 + math.cos(a) * r,
        size.height * .42 + math.sin(a) * r * 1.1,
      );
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  for (final (i, scale) in [.44, .37, .3, .22, .14, .07].indexed) {
    canvas
      ..drawPath(
        contour(scale),
        inkFill(Color.lerp(ink.mid, ink.pale, i / 6)!.withValues(alpha: .75)),
      )
      ..drawPath(contour(scale), inkLine(ink.shade, size.width * .006));
  }
  for (var i = 0; i < 12; i++) {
    final t = i / 12;
    canvas.drawCircle(
      Offset(
        size.width * (.08 + t * .84),
        size.height * (.72 - math.sin(t * math.pi) * .5),
      ),
      size.width * .012,
      inkFill(ink.shade),
    );
  }
}

/// Domed base under a giant planet.
void paintMoon(Canvas canvas, Size size, PosterInk ink) {
  final random = math.Random(9);
  for (var i = 0; i < 40; i++) {
    canvas.drawCircle(
      Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height * .7,
      ),
      size.width * (.003 + random.nextDouble() * .005),
      inkFill(Colors.white),
    );
  }
  final planet = Offset(size.width * .6, size.height * .3);
  canvas
    ..drawCircle(planet, size.width * .28, inkFill(ink.glow))
    ..drawCircle(
      planet.translate(size.width * .07, size.width * .05),
      size.width * .22,
      inkFill(ink.base.withValues(alpha: .55)),
    )
    ..drawOval(
      Rect.fromLTWH(
        -size.width * .3,
        size.height * .68,
        size.width * 1.6,
        size.height * .7,
      ),
      inkFill(ink.shade),
    )
    ..drawArc(
      Rect.fromCircle(
        center: Offset(size.width * .36, size.height * .7),
        radius: size.width * .15,
      ),
      math.pi,
      math.pi,
      true,
      inkFill(ink.pale),
    )
    ..drawRect(
      Rect.fromLTWH(
        size.width * .33,
        size.height * .7 - size.width * .07,
        size.width * .06,
        size.width * .07,
      ),
      inkFill(ink.mid),
    );
}

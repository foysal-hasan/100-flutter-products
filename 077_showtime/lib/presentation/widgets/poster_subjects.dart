import 'dart:math' as math;

import 'package:showtime/core/core.dart';

import 'poster_ink.dart';

/// A small whale leaping from a fountain ring.
void paintWhale(Canvas canvas, Size size, PosterInk ink) {
  final u = size.width * 0.1;
  for (var i = 0; i < 5; i++) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * .5, size.height * .8),
        width: size.width * (0.5 + i * 0.26),
        height: size.height * (0.07 + i * 0.05),
      ),
      inkLine(ink.pale.withValues(alpha: 0.75 - i * 0.14), size.width * .012),
    );
  }
  canvas
    ..save()
    ..translate(size.width * .5, size.height * .46)
    ..rotate(-0.42)
    ..drawPath(
      Path()
        ..moveTo(-u * 2.8, u * .3)
        ..cubicTo(-u * 2.6, -u * 2, u * 1.4, -u * 1.9, u * 2.4, -u * .1)
        ..cubicTo(u * 2.8, -u * .2, u * 3.1, -u * .8, u * 3, -u * 1.3)
        ..cubicTo(u * 3.9, -u * .7, u * 3.6, u * .3, u * 2.7, u * .5)
        ..cubicTo(u * 1.4, u * 1.7, -u * 2, u * 1.8, -u * 2.8, u * .3)
        ..close(),
      inkFill(ink.shade),
    )
    ..drawPath(
      Path()
        ..moveTo(-u * 2.7, u * .5)
        ..quadraticBezierTo(-u * .6, u * .7, u * 1.2, u * .9)
        ..quadraticBezierTo(-u * 1.4, u * 1.7, -u * 2.7, u * .5)
        ..close(),
      inkFill(ink.pale),
    )
    ..drawCircle(Offset(-u * 1.7, 0), u * .14, inkFill(ink.pale))
    ..restore();
  for (var i = 0; i < 7; i++) {
    canvas.drawCircle(
      Offset(
        size.width * (.24 + i * .035),
        size.height * (.2 + (i % 3) * .035),
      ),
      size.width * .011,
      inkFill(ink.pale),
    );
  }
}

/// Tall house with one lit window and an eye behind it.
void paintHouse(Canvas canvas, Size size, PosterInk ink) {
  canvas.drawCircle(
    Offset(size.width * .72, size.height * .2),
    size.width * .13,
    inkFill(ink.pale.withValues(alpha: .85)),
  );
  inkShape(canvas, size, ink.shade, [
    (.24, 1),
    (.24, .46),
    (.18, .46),
    (.4, .24),
    (.47, .3),
    (.47, .2),
    (.55, .2),
    (.55, .37),
    (.62, .44),
    (.82, .44),
    (.82, 1),
  ]);
  final window = Rect.fromCenter(
    center: Offset(size.width * .41, size.height * .42),
    width: size.width * .15,
    height: size.width * .15,
  );
  canvas
    ..drawCircle(
      window.center,
      size.width * .2,
      inkFill(ink.glow.withValues(alpha: .22)),
    )
    ..drawRect(window, inkFill(ink.pale))
    ..drawCircle(window.center, size.width * .04, inkFill(ink.shade));
  for (final (x, y) in [
    (.33, .58),
    (.5, .58),
    (.66, .52),
    (.33, .7),
    (.66, .66),
  ]) {
    canvas.drawRect(
      Rect.fromLTWH(
        x * size.width,
        y * size.height,
        size.width * .08,
        size.width * .11,
      ),
      inkFill(ink.mid),
    );
  }
}

/// Two pans facing off over one burner.
void paintKitchen(Canvas canvas, Size size, PosterInk ink) {
  void pan(double x, double y, double angle, Color color) {
    final r = size.width * .24;
    canvas
      ..save()
      ..translate(size.width * x, size.height * y)
      ..rotate(angle)
      ..drawLine(Offset(r, 0), Offset(r * 2.6, 0), inkLine(ink.shade, r * .22))
      ..drawCircle(Offset.zero, r, inkFill(ink.shade))
      ..drawCircle(Offset.zero, r * .8, inkFill(color))
      ..drawCircle(Offset(-r * .2, -r * .1), r * .42, inkFill(ink.pale))
      ..drawCircle(Offset(-r * .2, -r * .1), r * .17, inkFill(ink.glow))
      ..restore();
  }

  pan(.36, .26, -.5, ink.mid);
  pan(.62, .58, 2.6, ink.mid);
}

/// Two linked rings, one of them missing its stone.
void paintRings(Canvas canvas, Size size, PosterInk ink) {
  final r = size.width * .22;
  final left = Offset(size.width * .37, size.height * .4);
  final right = Offset(size.width * .63, size.height * .46);
  canvas
    ..drawCircle(left, r, inkLine(ink.pale, r * .2))
    ..drawCircle(right, r, inkLine(ink.shade, r * .2))
    ..drawArc(
      Rect.fromCircle(center: left, radius: r),
      -.5,
      .9,
      false,
      inkLine(ink.pale, r * .2),
    )
    ..save()
    ..translate(left.dx, left.dy - r * 1.3)
    ..rotate(math.pi / 4)
    ..drawRect(
      Rect.fromCenter(center: Offset.zero, width: r * .5, height: r * .5),
      inkFill(Colors.white),
    )
    ..restore();
}

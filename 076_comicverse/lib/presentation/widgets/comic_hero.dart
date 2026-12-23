import 'dart:math' as math;

import 'package:comicverse/core/core.dart';

import 'ink.dart';

/// Draws the lead character, dressed for [genre].
void paintHero(
  Canvas canvas,
  Size size,
  math.Random random,
  Color color,
  String genre,
) {
  final u = size.shortestSide * 0.13;
  final tilt = random.nextDouble() * 0.6 - 0.3;
  canvas
    ..save()
    ..translate(
      size.width * (0.35 + random.nextDouble() * 0.3),
      size.height * 0.62,
    )
    ..rotate(tilt);
  if (random.nextBool()) canvas.scale(-1, 1);
  final ink = Paint()..color = inkColor;
  final limb = Paint()
    ..color = inkColor
    ..strokeWidth = u * 0.42
    ..strokeCap = StrokeCap.round;
  if (genre != 'Mystery') {
    canvas.drawPath(
      Path()
        ..moveTo(0, -u)
        ..quadraticBezierTo(-u * 1.8, 0, -u * 2.2, u * 1.8)
        ..quadraticBezierTo(-u * 0.6, u, u * 0.6, u * 1.4)
        ..close(),
      Paint()..color = genre == 'Horror' ? color : captionYellow,
    );
  }
  final hand = random.nextBool()
      ? Offset(u * 1.6, -u * 1.5)
      : Offset(u * 1.7, -u * .2);
  canvas
    ..drawLine(Offset(u * .2, u), Offset(u * .9, u * 2.2), limb)
    ..drawLine(Offset(-u * .2, u), Offset(-u * .7, u * 2.3), limb)
    ..drawLine(Offset(u * .3, -u * .6), hand, limb)
    ..drawLine(Offset(-u * .3, -u * .6), Offset(-u * 1.1, u * .3), limb)
    ..drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-u * .55, -u, u * 1.1, u * 2.1),
        Radius.circular(u * .4),
      ),
      ink,
    )
    ..drawCircle(Offset(0, -u * 1.5), u * .6, ink);
  _costume(canvas, u, hand, ink, color, genre);
  canvas.restore();
}

/// Head and prop that tell the genres apart.
void _costume(
  Canvas canvas,
  double u,
  Offset hand,
  Paint ink,
  Color color,
  String genre,
) {
  final white = Paint()..color = Colors.white;
  switch (genre) {
    case 'Sci-Fi':
      canvas
        ..drawCircle(Offset(0, -u * 1.5), u * .78, white)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-u * .5, -u * 1.8, u, u * .6),
            Radius.circular(u * .3),
          ),
          Paint()..color = color,
        );
    case 'Horror':
      canvas
        ..drawPath(
          Path()
            ..moveTo(0, -u * 2.7)
            ..quadraticBezierTo(-u * 1.1, -u * 1.7, -u * .8, -u * .6)
            ..lineTo(u * .8, -u * .6)
            ..quadraticBezierTo(u * 1.1, -u * 1.7, 0, -u * 2.7)
            ..close(),
          ink,
        )
        ..drawCircle(Offset(-u * .2, -u * 1.5), u * .1, white)
        ..drawCircle(Offset(u * .2, -u * 1.5), u * .1, white);
    case 'Mystery':
      canvas
        ..drawOval(
          Rect.fromCenter(
            center: Offset(0, -u * 1.85),
            width: u * 2.1,
            height: u * .4,
          ),
          ink,
        )
        ..drawRect(Rect.fromLTWH(-u * .55, -u * 2.6, u * 1.1, u * .8), ink)
        ..drawRect(
          Rect.fromLTWH(-u * .55, -u * 2.1, u * 1.1, u * .18),
          Paint()..color = captionYellow,
        )
        ..drawCircle(
          hand,
          u * .5,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = u * .16,
        );
    case 'Action':
      canvas
        ..drawLine(
          hand,
          hand + Offset(u * .9, -u * 1.7),
          Paint()
            ..color = Colors.white
            ..strokeWidth = u * .2,
        )
        ..drawRect(
          Rect.fromLTWH(-u * .62, -u * 1.75, u * 1.24, u * .22),
          Paint()..color = captionYellow,
        );
    default:
      canvas.drawRect(Rect.fromLTWH(-u * .4, -u * 1.65, u * .8, u * .2), white);
  }
}

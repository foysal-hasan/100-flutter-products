import 'dart:math' as math;

import 'package:pageturner/core/core.dart';

/// Foil illustrations by motif name, in tones of one cloth colour.
class CoverScenes {
  const CoverScenes(this.color);

  static const foil = Color(0xFFF4E2B8);

  final Color color;

  Color shade(double by) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness + by).clamp(0.04, .96)).toColor();
  }

  Paint get _foil => Paint()..color = foil;

  Paint stroke(double width) => Paint()
    ..color = foil
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width;

  Paint get _dark => Paint()..color = shade(-.14);
  Paint get _light => Paint()..color = shade(.12);

  static Path _shape(List<(double, double)> points) =>
      Path()..addPolygon([for (final (x, y) in points) Offset(x, y)], true);

  void draw(Canvas c, String motif) {
    switch (motif) {
      case 'lighthouse':
        c
          ..drawPath(_shape([(.53, .67), (0, .52), (0, .86)]), _light)
          ..drawPath(_shape([(.53, .67), (1, .52), (1, .86)]), _light)
          ..drawPath(
            _shape([(.47, 1.16), (.49, .74), (.57, .74), (.59, 1.16)]),
            _foil,
          )
          ..drawRect(const Rect.fromLTRB(.485, .63, .575, .72), _foil)
          ..drawPath(_shape([(.47, .63), (.53, .56), (.59, .63)]), _foil)
          ..drawRect(const Rect.fromLTRB(.476, .86, .584, .94), _dark);
        _water(c, 1.15);
      case 'clock':
        c
          ..drawCircle(const Offset(.53, .84), .25, _foil)
          ..drawCircle(const Offset(.53, .84), .21, _dark);
        for (var i = 0; i < 12; i++) {
          final a = i * math.pi / 6;
          c.drawLine(
            Offset(.53 + math.cos(a) * .165, .84 + math.sin(a) * .165),
            Offset(.53 + math.cos(a) * .19, .84 + math.sin(a) * .19),
            stroke(i % 3 == 0 ? .016 : .008),
          );
        }
        c
          ..drawLine(
            const Offset(.53, .84),
            const Offset(.53, .7),
            stroke(.014),
          )
          ..drawLine(
            const Offset(.53, .84),
            const Offset(.62, .89),
            stroke(.014),
          )
          ..drawLine(
            const Offset(.53, 1.09),
            const Offset(.53, 1.18),
            stroke(.01),
          )
          ..drawCircle(const Offset(.53, 1.21), .04, _foil);
      case 'tree':
        c.drawOval(const Rect.fromLTRB(-.2, 1.13, 1.3, 1.9), _dark);
        for (final (x, y, r) in [
          (.53, .72, .17),
          (.38, .82, .13),
          (.68, .82, .13),
          (.53, .88, .15),
        ]) {
          c.drawCircle(Offset(x, y), r, _light);
        }
        c
          ..drawLine(
            const Offset(.53, 1.17),
            const Offset(.53, .84),
            stroke(.034),
          )
          ..drawLine(
            const Offset(.53, .98),
            const Offset(.41, .85),
            stroke(.016),
          )
          ..drawLine(
            const Offset(.53, .94),
            const Offset(.65, .82),
            stroke(.016),
          );
        for (final (x, y) in [
          (.4, .74),
          (.6, .66),
          (.68, .86),
          (.47, .84),
          (.52, .6),
        ]) {
          c.drawCircle(Offset(x, y), .023, _foil);
        }
      case 'map':
        for (var i = 5; i > 0; i--) {
          c.drawOval(
            Rect.fromCenter(
              center: Offset(.53 + i * .008, .86 - i * .008),
              width: i * .15,
              height: i * .115,
            ),
            stroke(.006),
          );
        }
        c
          ..drawRect(const Rect.fromLTRB(.485, .83, .575, .9), _foil)
          ..drawPath(_shape([(.465, .835), (.53, .77), (.595, .835)]), _foil)
          ..drawPath(
            Path()
              ..moveTo(.53, .9)
              ..cubicTo(.42, 1.02, .7, 1.08, .5, 1.24),
            stroke(.012),
          );
      case 'train':
        c
          ..drawPath(
            _shape([(.5, .8), (.56, .8), (.86, 1.45), (.2, 1.45)]),
            _dark,
          )
          ..drawLine(
            const Offset(.51, .82),
            const Offset(.33, 1.3),
            stroke(.012),
          )
          ..drawLine(
            const Offset(.55, .82),
            const Offset(.73, 1.3),
            stroke(.012),
          );
        for (var i = 0; i < 6; i++) {
          final y = .86 + i * i * .015 + i * .012;
          final half = .03 + (y - .82) * .42;
          c.drawLine(Offset(.53 - half, y), Offset(.53 + half, y), stroke(.01));
        }
        c
          ..drawRRect(
            RRect.fromLTRBR(.41, .54, .65, .82, const Radius.circular(.06)),
            _foil,
          )
          ..drawRect(const Rect.fromLTRB(.45, .6, .61, .69), _dark)
          ..drawCircle(const Offset(.47, .76), .02, _dark)
          ..drawCircle(const Offset(.59, .76), .02, _dark);
      case 'storm':
        for (final (x, y, r) in [
          (.38, .7, .11),
          (.54, .63, .14),
          (.69, .71, .1),
        ]) {
          c.drawCircle(Offset(x, y), r, _light);
        }
        c
          ..drawRect(const Rect.fromLTRB(.38, .7, .69, .81), _light)
          ..drawPath(
            _shape([
              (.56, .74),
              (.46, .9),
              (.53, .9),
              (.47, 1.04),
              (.63, .86),
              (.55, .86),
              (.62, .74),
            ]),
            _foil,
          )
          ..drawPath(
            _shape([(.4, 1.1), (.66, 1.1), (.6, 1.18), (.46, 1.18)]),
            _foil,
          );
        _water(c, 1.16);
      case 'leaf':
        for (final (x, y, a, s) in [
          (.53, .84, 0.0, 1.0),
          (.36, .98, -.8, .74),
          (.7, .98, .8, .74),
        ]) {
          c
            ..save()
            ..translate(x, y)
            ..rotate(a)
            ..scale(s)
            ..drawPath(
              Path()
                ..moveTo(0, -.24)
                ..quadraticBezierTo(.17, 0, 0, .24)
                ..quadraticBezierTo(-.17, 0, 0, -.24),
              _foil,
            )
            ..drawLine(
              const Offset(0, -.17),
              const Offset(0, .24),
              Paint()
                ..color = color
                ..strokeWidth = .012,
            )
            ..restore();
        }
        c.drawLine(
          const Offset(.53, 1.06),
          const Offset(.53, 1.26),
          stroke(.014),
        );
      case 'inn':
        c
          ..drawCircle(const Offset(.72, .58), .07, _foil)
          ..drawRect(const Rect.fromLTRB(.3, .82, .74, 1.14), _dark)
          ..drawPath(_shape([(.26, .83), (.52, .64), (.78, .83)]), _dark);
        for (final (x, y) in [
          (.36, .88),
          (.49, .88),
          (.62, .88),
          (.36, 1.01),
          (.62, 1.01),
        ]) {
          c.drawRect(Rect.fromLTWH(x, y, .065, .075), _foil);
        }
        c.drawRect(const Rect.fromLTRB(.485, 1.0, .56, 1.14), _light);
        _water(c, 1.14);
      case 'bread':
        c
          ..drawOval(const Rect.fromLTRB(.25, .74, .81, 1.1), _foil)
          ..drawRect(const Rect.fromLTRB(.2, 1.09, .86, 1.115), _light);
        for (var i = 0; i < 3; i++) {
          c.drawArc(
            Rect.fromLTWH(.34 + i * .13, .78, .13, .22),
            -2.2,
            1.5,
            false,
            Paint()
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = .018,
          );
        }
        for (var i = 0; i < 3; i++) {
          final x = .42 + i * .11;
          c.drawPath(
            Path()
              ..moveTo(x, .7)
              ..cubicTo(x - .06, .65, x + .06, .6, x, .54),
            stroke(.012),
          );
        }
      case 'ferry':
        c
          ..drawPath(
            _shape([(.24, .96), (.82, .96), (.73, 1.13), (.33, 1.13)]),
            _foil,
          )
          ..drawRect(const Rect.fromLTRB(.36, .84, .7, .95), _light)
          ..drawRect(const Rect.fromLTRB(.55, .7, .62, .84), _foil);
        for (var i = 0; i < 4; i++) {
          c.drawCircle(Offset(.41 + i * .08, .895), .018, _foil);
        }
        for (final (x, y, r) in [
          (.6, .63, .03),
          (.65, .57, .04),
          (.73, .52, .05),
        ]) {
          c.drawCircle(Offset(x, y), r, _light);
        }
        _water(c, 1.12);
      default:
        c.drawCircle(const Offset(.53, .86), .2, _foil);
    }
  }

  void _water(Canvas c, double top) {
    c.drawRect(Rect.fromLTRB(0, top, 1, 1.5), _dark);
    for (var row = 0; row < 3; row++) {
      final path = Path()..moveTo(.1, top + .035 + row * .055);
      for (var x = 1; x <= 24; x++) {
        path.lineTo(
          .1 + x * .036,
          top + .035 + row * .055 + math.sin(x * .9 + row * 2) * .009,
        );
      }
      c.drawPath(path, stroke(.006));
    }
  }
}

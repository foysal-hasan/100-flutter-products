import 'dart:math' as math;

import 'package:cinelog/core/core.dart';

import 'poster_ink.dart';

/// More illustrations by motif name.
final Map<String, PosterScene> morePosterScenes = {
  'bread': (c, ink) {
    c
      ..drawLine(
        const Offset(.3, .12),
        const Offset(.3, 1.2),
        ink.line(.1, .022),
      )
      ..drawPath(
        Path()
          ..moveTo(.31, .16)
          ..quadraticBezierTo(.52, .08, .66, .18)
          ..quadraticBezierTo(.8, .26, .92, .18)
          ..lineTo(.92, .54)
          ..quadraticBezierTo(.78, .62, .64, .54)
          ..quadraticBezierTo(.5, .46, .31, .54)
          ..close(),
        ink.fill(.94),
      )
      ..drawCircle(const Offset(.62, .36), .1, ink.fill(.46, -14));
    for (var i = 0; i < 3; i++) {
      c.drawOval(
        Rect.fromLTWH(.14 + i * .22, .92 + i % 2 * .06, .34, .22),
        ink.fill(.3 + i * .12, -10),
      );
    }
    c.drawRect(const Rect.fromLTRB(0, 1.12, 1, 1.5), ink.fill(.12));
  },
  'leaf': (c, ink) {
    for (final (x, y, a, s) in [
      (.2, .2, .6, .7),
      (.82, .3, -.7, .9),
      (.12, .8, 1.1, .9),
      (.9, .92, -1.2, 1.1), //
    ]) {
      c
        ..save()
        ..translate(x, y)
        ..rotate(a)
        ..scale(s)
        ..drawPath(
          Path()
            ..moveTo(0, -.34)
            ..quadraticBezierTo(.24, 0, 0, .34)
            ..quadraticBezierTo(-.24, 0, 0, -.34),
          ink.fill(.18),
        )
        ..drawLine(
          const Offset(0, -.3),
          const Offset(0, .3),
          ink.line(.36, .01),
        )
        ..restore();
    }
    c
      ..drawCircle(const Offset(.5, .66), .17, ink.fill(.76))
      ..drawCircle(const Offset(.44, .64), .026, ink.fill(.05))
      ..drawCircle(const Offset(.56, .64), .026, ink.fill(.05))
      ..drawCircle(const Offset(.5, .7), .012, ink.fill(.3));
  },
  'river': (c, ink) {
    c
      ..drawPath(
        shape([(0, .7), (.3, .38), (.62, .74), (1, .46), (1, 1.5), (0, 1.5)]),
        ink.fill(.2),
      )
      ..drawPath(
        Path()
          ..moveTo(.56, .72)
          ..cubicTo(.3, .86, .74, .96, .44, 1.1)
          ..cubicTo(.24, 1.2, .3, 1.3, .1, 1.5)
          ..lineTo(.92, 1.5)
          ..cubicTo(.6, 1.3, .84, 1.16, .74, 1.04)
          ..cubicTo(.64, .92, .52, .84, .6, .72)
          ..close(),
        ink.fill(.78),
      )
      ..drawRect(const Rect.fromLTRB(.44, .92, .52, 1.06), ink.fill(.08))
      ..drawPath(shape([(.43, .92), (.48, .78), (.53, .92)]), ink.fill(.08));
  },
  'beam': (c, ink) {
    c
      ..drawPath(
        shape([(.2, .5), (1.1, .12), (1.1, 1.0)]),
        Paint()..color = ink.fill(.95, 20).color.withValues(alpha: .5),
      )
      ..drawRect(const Rect.fromLTRB(.06, .42, .26, .62), ink.fill(.08))
      ..drawCircle(const Offset(.1, .36), .07, ink.line(.08, .02))
      ..drawCircle(const Offset(.23, .36), .055, ink.line(.08, .02))
      ..drawRect(const Rect.fromLTRB(0, 1.12, 1, 1.5), ink.fill(.08));
    for (var i = 0; i < 5; i++) {
      c.drawCircle(Offset(.12 + i * .19, 1.1), .06, ink.fill(.08));
    }
  },
  'mountain': (c, ink) {
    c
      ..drawCircle(const Offset(.72, .34), .1, ink.fill(.92))
      ..drawPath(shape([(.02, 1.1), (.46, .32), (.98, 1.1)]), ink.fill(.2))
      ..drawPath(
        shape([
          (.46, .32),
          (.33, .56),
          (.42, .52),
          (.49, .6),
          (.55, .5),
          (.61, .55),
        ]),
        ink.fill(.94),
      )
      ..drawPath(shape([(.4, 1.2), (.82, .62), (1.3, 1.2)]), ink.fill(.12))
      ..drawRect(const Rect.fromLTRB(0, 1.08, 1, 1.5), ink.fill(.76));
    for (var i = 0; i < 3; i++) {
      person(c, .24 + i * .08, 1.16 + i * .01, .09, ink.fill(.06));
    }
  },
  'road': (c, ink) {
    c
      ..drawCircle(const Offset(.5, .62), .2, ink.fill(.86, 20))
      ..drawRect(const Rect.fromLTRB(0, .7, 1, 1.5), ink.fill(.2))
      ..drawPath(
        shape([(.47, .7), (.53, .7), (.98, 1.5), (.02, 1.5)]),
        ink.fill(.08),
      );
    for (var i = 0; i < 5; i++) {
      final y = .74 + i * i * .038;
      c.drawPath(
        shape([
          (.498 - i * .003, y),
          (.502 + i * .003, y),
          (.508 + i * .006, y + .03 + i * .014),
          (.492 - i * .006, y + .03 + i * .014),
        ]),
        ink.fill(.92),
      );
    }
    c.drawRRect(
      RRect.fromLTRBR(.55, .92, .74, 1.02, const Radius.circular(.03)),
      ink.fill(.66, -20),
    );
  },
  'door': (c, ink) {
    c
      ..drawRect(const Rect.fromLTRB(0, 1.06, 1, 1.5), ink.fill(.14))
      ..drawPath(
        shape([(.36, 1.06), (.64, 1.06), (.92, 1.5), (.2, 1.5)]),
        ink.fill(.86, 24),
      )
      ..drawRect(const Rect.fromLTRB(.34, .34, .66, 1.06), ink.fill(.94, 24))
      ..drawPath(
        shape([(.66, .34), (.84, .28), (.84, 1.14), (.66, 1.06)]),
        ink.fill(.1),
      );
    person(c, .5, 1.06, .5, ink.fill(.06));
  },
  'boat': (c, ink) {
    for (var i = 0; i < 4; i++) {
      final y = .78 + i * .13;
      final path = Path()..moveTo(0, 1.5);
      for (var x = 0; x <= 30; x++) {
        path.lineTo(
          x / 30,
          y + .025 * math.sin(x / 30 * math.pi * 4 + i * 1.6),
        );
      }
      if (i == 1) {
        c
          ..drawPath(
            shape([(.28, .8), (.72, .8), (.62, .96), (.38, .96)]),
            ink.fill(.94),
          )
          ..drawPath(shape([(.5, .48), (.62, .8), (.38, .8)]), ink.fill(.82));
      }
      c.drawPath(
        path
          ..lineTo(1, 1.5)
          ..close(),
        ink.fill(.44 - i * .1),
      );
    }
  },
  'window': (c, ink) {
    c
      ..drawRect(const Rect.fromLTRB(.14, .2, .86, .84), ink.fill(.86, 30))
      ..drawCircle(const Offset(.64, .42), .1, ink.fill(.96))
      ..drawRect(const Rect.fromLTRB(.48, .2, .52, .84), ink.fill(.14))
      ..drawRect(const Rect.fromLTRB(.14, .5, .86, .53), ink.fill(.14))
      ..drawRect(const Rect.fromLTRB(.1, .98, .9, 1.03), ink.fill(.1))
      ..drawRect(const Rect.fromLTRB(.47, 1.03, .53, 1.4), ink.fill(.1));
    person(c, .24, 1.12, .44, ink.fill(.08));
    person(c, .76, 1.12, .44, ink.fill(.08));
  },
  'field': (c, ink) {
    c
      ..drawCircle(const Offset(.26, .4), .13, ink.fill(.94, 20))
      ..drawRect(const Rect.fromLTRB(0, .78, 1, 1.5), ink.fill(.34));
    for (var i = -3; i < 9; i++) {
      c.drawPath(
        shape([
          (.5 + (i - 2.5) * .03, .78),
          (.5 + (i - 2) * .03, .78),
          (.5 + (i - 2) * .36, 1.5),
          (.5 + (i - 2.5) * .36, 1.5),
        ]),
        ink.fill(.6, 10),
      );
    }
    c
      ..drawRect(const Rect.fromLTRB(.7, .42, .73, .8), ink.fill(.08))
      ..drawCircle(const Offset(.715, .4), .13, ink.fill(.14));
  },
  'moon': (c, ink) {
    c
      ..drawCircle(const Offset(.5, .5), .34, ink.fill(.9, 150))
      ..drawCircle(const Offset(.38, .42), .05, ink.fill(.78, 150))
      ..drawCircle(const Offset(.6, .6), .075, ink.fill(.78, 150))
      ..drawCircle(const Offset(.62, .36), .03, ink.fill(.78, 150))
      ..drawOval(const Rect.fromLTRB(-.3, 1.0, 1.3, 1.9), ink.fill(.1))
      ..drawLine(
        const Offset(.5, .84),
        const Offset(.5, .94),
        ink.line(.95, .006),
      );
    person(c, .5, 1.08, .16, ink.fill(.94));
  },
};

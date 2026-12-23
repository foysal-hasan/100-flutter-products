import 'dart:math' as math;

import 'package:cinelog/core/core.dart';

import 'poster_ink.dart';

/// Illustrations by motif name, on a sheet of 1 by 1.5 units.
final Map<String, PosterScene> posterScenes = {
  'horizon': (c, ink) {
    c
      ..drawCircle(const Offset(.5, .72), .24, ink.fill(.86, 14))
      ..drawRect(const Rect.fromLTRB(0, .84, 1, 1.5), ink.fill(.72));
    for (var i = 0; i < 6; i++) {
      final y = .87 + math.pow(i, 1.6) * .034;
      c.drawLine(Offset(0, y), Offset(1, y), ink.line(.5, .004 + i * .002));
    }
    person(c, .42, 1.0, .24, ink.fill(.08));
    person(c, .57, .98, .22, ink.fill(.08));
  },
  'planet': (c, ink) {
    for (var i = 0; i < 26; i++) {
      c.drawCircle(
        Offset(i * .377 % 1, i * .533 % 1.2),
        .003 + i % 3 * .002,
        ink.fill(.95),
      );
    }
    c
      ..drawCircle(const Offset(.62, .62), .3, ink.fill(.68, -30))
      ..drawCircle(const Offset(.54, .54), .3, ink.fill(.54, -20))
      ..save()
      ..translate(.6, .6)
      ..rotate(-.35)
      ..drawOval(
        Rect.fromCenter(center: Offset.zero, width: 1.05, height: .22),
        ink.line(.9, .014),
      )
      ..restore();
    person(c, .24, 1.12, .18, ink.fill(.96));
  },
  'cabin': (c, ink) {
    for (final (x, h) in [(.08, .6), (.26, .8), (.78, .74), (.94, .56)]) {
      c.drawPath(
        shape([(x, 1.0 - h), (x - .16, 1.05), (x + .16, 1.05)]),
        ink.fill(.12, 60),
      );
    }
    c
      ..drawRect(const Rect.fromLTRB(0, 1.03, 1, 1.5), ink.fill(.16, 30))
      ..drawRect(const Rect.fromLTRB(.28, .78, .74, 1.05), ink.fill(.38))
      ..drawPath(shape([(.22, .8), (.51, .56), (.8, .8)]), ink.fill(.1))
      ..drawRect(const Rect.fromLTRB(.46, .87, .57, 1.05), ink.fill(.08));
    for (final x in [.33, .62]) {
      c.drawRect(Rect.fromLTWH(x, .86, .08, .09), ink.fill(.88, 10));
    }
  },
  'tower': (c, ink) {
    c
      ..drawRect(const Rect.fromLTRB(.24, .1, .76, 1.5), ink.fill(.12))
      ..drawLine(
        const Offset(.5, 0),
        const Offset(.5, .66),
        ink.line(.6, .006),
      );
    for (var row = 0; row < 12; row++) {
      for (var i = 0; i < 4; i++) {
        final isLit = row == 6 && i == 1;
        c.drawRect(
          Rect.fromLTWH(.285 + i * .115, .16 + row * .1, .08, .062),
          isLit ? ink.fill(.95, 60) : ink.fill(.26 + (row + i) % 3 * .05),
        );
      }
    }
    c.drawRect(const Rect.fromLTRB(.44, .8, .68, .83), ink.fill(.9));
    person(c, .6, .8, .13, ink.fill(.94));
  },
  'letter': (c, ink) {
    for (final (x, y, a, s) in [
      (.3, .34, -.3, .62), (.7, .62, .25, .8), (.4, .92, -.12, 1.0), //
    ]) {
      c
        ..save()
        ..translate(x, y)
        ..rotate(a)
        ..scale(s)
        ..drawRect(const Rect.fromLTRB(-.25, -.16, .25, .16), ink.fill(.92))
        ..drawPath(
          Path()
            ..moveTo(-.25, -.16)
            ..lineTo(0, .03)
            ..lineTo(.25, -.16),
          ink.line(.5, .012),
        )
        ..drawCircle(const Offset(0, .03), .035, ink.fill(.4, 20))
        ..restore();
    }
  },
  'kite': (c, ink) {
    c
      ..drawPath(
        shape([(.62, .14), (.88, .4), (.66, .78), (.42, .44)]),
        ink.fill(.9, -120),
      )
      ..drawPath(shape([(.62, .14), (.88, .4), (.64, .43)]), ink.fill(.7, -130))
      ..drawPath(
        Path()
          ..moveTo(.66, .78)
          ..cubicTo(.7, 1, .3, .8, .27, 1.09),
        ink.line(.95, .007),
      )
      ..drawOval(const Rect.fromLTRB(-.3, 1.1, .7, 1.9), ink.fill(.2))
      ..drawOval(const Rect.fromLTRB(.4, 1.16, 1.4, 1.9), ink.fill(.14));
    person(c, .25, 1.13, .16, ink.fill(.06));
  },
  'signal': (c, ink) {
    for (var i = 1; i < 8; i++) {
      c.drawArc(
        Rect.fromCircle(center: const Offset(.5, .5), radius: i * .085),
        -math.pi * .8 - i * .12,
        math.pi * 1.2,
        false,
        ink.line(.3 + i * .07, .012),
      );
    }
    c
      ..drawPath(
        shape([(.49, .5), (.51, .5), (.6, 1.1), (.4, 1.1)]),
        ink.fill(.9),
      )
      ..drawCircle(const Offset(.5, .5), .035, ink.fill(.7, 160))
      ..drawRect(const Rect.fromLTRB(0, 1.08, 1, 1.5), ink.fill(.1));
  },
  'umbrella': (c, ink) {
    for (var i = 0; i < 34; i++) {
      final x = i * .309 % 1;
      final y = i * .467 % 1.5;
      c.drawLine(Offset(x, y), Offset(x - .025, y + .09), ink.line(.7, .005));
    }
    c
      ..drawArc(
        const Rect.fromLTRB(.16, .38, .84, 1.06),
        math.pi,
        math.pi,
        true,
        ink.fill(.88, 30),
      )
      ..drawArc(
        const Rect.fromLTRB(.36, .38, .64, 1.06),
        math.pi,
        math.pi,
        true,
        ink.fill(.66, 30),
      )
      ..drawLine(
        const Offset(.5, .72),
        const Offset(.5, 1.02),
        ink.line(.08, .016),
      );
    person(c, .43, 1.2, .38, ink.fill(.08));
    person(c, .6, 1.2, .34, ink.fill(.1));
  },
  'mask': (c, ink) {
    c
      ..drawCircle(const Offset(.5, .58), .36, ink.fill(.9))
      ..drawPath(
        Path()
          ..addArc(
            Rect.fromCircle(center: const Offset(.5, .58), radius: .36),
            -math.pi / 2,
            math.pi,
          )
          ..close(),
        ink.fill(.12),
      )
      ..drawOval(const Rect.fromLTRB(.27, .47, .41, .55), ink.fill(.1))
      ..drawOval(const Rect.fromLTRB(.59, .47, .73, .55), ink.fill(.9))
      ..drawArc(
        const Rect.fromLTRB(.32, .56, .68, .8),
        .3,
        math.pi / 2 - .3,
        false,
        ink.line(.9, .02),
      )
      ..drawArc(
        const Rect.fromLTRB(.32, .74, .68, .96),
        -math.pi + .3,
        math.pi / 2 - .3,
        false,
        ink.line(.1, .02),
      );
  },
};

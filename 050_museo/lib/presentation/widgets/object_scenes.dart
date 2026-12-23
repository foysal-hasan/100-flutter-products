import 'dart:math' as math;

import 'package:museo/core/core.dart';

import 'painting_palette.dart';

/// Compositions built around an object or a person.
class ObjectScenes extends Palette {
  const ObjectScenes(super.color, this.seed);

  final int seed;

  void figure(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final unit = math.min(w, h * 0.8);
    wash(canvas, size, [tone(-20, 0.5, 0.3), tone(10, 0.6, 0.46)]);
    final center = w * 0.5;
    canvas
      ..drawCircle(
        Offset(center, h * 0.36),
        unit * 0.42,
        fill(tone(30, 0.7, 0.62).withValues(alpha: 0.4)),
      )
      ..drawPath(
        Path()
          ..moveTo(center - unit * 0.42, h)
          ..quadraticBezierTo(
            center - unit * 0.36,
            h * 0.56,
            center - unit * 0.08,
            h * 0.54,
          )
          ..lineTo(center + unit * 0.08, h * 0.54)
          ..quadraticBezierTo(
            center + unit * 0.38,
            h * 0.57,
            center + unit * 0.44,
            h,
          )
          ..close(),
        fill(tone(0, 1, 0.42)),
      )
      ..drawRect(
        Rect.fromLTRB(
          center - unit * 0.055,
          h * 0.44,
          center + unit * 0.055,
          h * 0.57,
        ),
        fill(const Color(0xFFD9A07A)),
      )
      ..drawOval(
        Rect.fromCenter(
          center: Offset(center, h * 0.35),
          width: unit * 0.27,
          height: unit * 0.35,
        ),
        fill(const Color(0xFFE8B892)),
      )
      ..drawArc(
        Rect.fromCenter(
          center: Offset(center, h * 0.32),
          width: unit * 0.33,
          height: unit * 0.38,
        ),
        math.pi * 0.96,
        math.pi * 1.08,
        true,
        fill(tone(-30, 0.5, 0.16)),
      );
    final feature = Paint()
      ..color = const Color(0xFF5A3524)
      ..strokeWidth = math.max(1, unit * 0.012)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final side in [-1, 1]) {
      canvas.drawLine(
        Offset(center + side * unit * 0.075, h * 0.36),
        Offset(center + side * unit * 0.035, h * 0.36),
        feature,
      );
    }
    canvas
      ..drawLine(
        Offset(center, h * 0.365),
        Offset(center - unit * 0.015, h * 0.40),
        feature,
      )
      ..drawLine(
        Offset(center - unit * 0.03, h * 0.43),
        Offset(center + unit * 0.03, h * 0.43),
        feature,
      );
  }

  void interior(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas
      ..drawRect(Offset.zero & size, fill(tone(0, 0.4, 0.66)))
      ..drawPath(
        Path()
          ..moveTo(0, h)
          ..lineTo(w * 0.24, h * 0.66)
          ..lineTo(w, h * 0.66)
          ..lineTo(w, h)
          ..close(),
        fill(tone(-14, 0.5, 0.34)),
      )
      ..drawPath(
        Path()
          ..lineTo(w * 0.24, h * 0.12)
          ..lineTo(w * 0.24, h * 0.66)
          ..lineTo(0, h)
          ..close(),
        fill(tone(0, 0.4, 0.5)),
      );
    final window = Rect.fromLTWH(w * 0.52, h * 0.16, w * 0.32, h * 0.32);
    canvas
      ..drawRect(window.inflate(w * 0.018), fill(tone(20, 0.3, 0.9)))
      ..drawRect(window, fill(tone(50, 0.7, 0.84)));
    final bar = fill(tone(20, 0.3, 0.92));
    canvas
      ..drawRect(
        Rect.fromCenter(
          center: window.center,
          width: w * 0.014,
          height: window.height,
        ),
        bar,
      )
      ..drawRect(
        Rect.fromCenter(
          center: window.center,
          width: window.width,
          height: w * 0.014,
        ),
        bar,
      )
      ..drawPath(
        Path()
          ..moveTo(window.left, h * 0.7)
          ..lineTo(window.right, h * 0.7)
          ..lineTo(window.right - w * 0.14, h * 0.96)
          ..lineTo(window.left - w * 0.18, h * 0.96)
          ..close(),
        fill(tone(50, 0.7, 0.8).withValues(alpha: 0.4)),
      );
    final wood = fill(tone(-20, 0.7, 0.2));
    final x = w * (0.28 + (seed % 3) * 0.05);
    canvas
      ..drawRect(Rect.fromLTWH(x, h * 0.42, w * 0.03, h * 0.44), wood)
      ..drawRect(Rect.fromLTWH(x, h * 0.64, w * 0.2, h * 0.035), wood)
      ..drawRect(
        Rect.fromLTWH(x + w * 0.17, h * 0.64, w * 0.03, h * 0.22),
        wood,
      )
      ..drawRect(Rect.fromLTWH(x, h * 0.45, w * 0.055, h * 0.03), wood);
  }

  void sculpture(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    wash(canvas, size, [tone(10, 0.15, 0.86), tone(10, 0.12, 0.74)]);
    canvas
      ..drawRect(Rect.fromLTRB(0, h * 0.8, w, h), fill(tone(0, 0.12, 0.62)))
      ..drawRect(
        Rect.fromLTRB(w * 0.3, h * 0.7, w * 0.7, h * 0.9),
        fill(const Color(0xFFF4F1EC)),
      )
      ..drawRect(
        Rect.fromLTRB(w * 0.58, h * 0.7, w * 0.7, h * 0.9),
        fill(const Color(0xFFD8D3CA)),
      );
    final r = size.shortestSide * 0.16;
    final body = Rect.fromCircle(
      center: Offset(w * 0.5, h * 0.7 - r),
      radius: r,
    );
    Paint metal(Rect area) => Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.5),
        radius: 1,
        colors: [tone(14, 0.8, 0.8), tone(0, 1, 0.42), tone(-10, 1, 0.16)],
      ).createShader(area);
    if (seed.isEven) {
      final left = body.translate(-r * 0.85, 0);
      final right = body.translate(r * 0.85, 0);
      canvas
        ..drawCircle(left.center, r * 0.8, metal(left))
        ..drawCircle(right.center, r * 0.8, metal(right));
    } else {
      canvas.drawCircle(body.center, r, metal(body));
    }
    final ring = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.7 - r * 2.5),
      width: r * 2.6,
      height: r * 1.1,
    );
    canvas
      ..drawRect(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.7 - r * 2),
          width: r * 0.14,
          height: r * 2.4,
        ),
        fill(tone(0, 0.9, 0.24)),
      )
      ..drawOval(
        ring,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.2
          ..shader = metal(ring).shader,
      );
  }

  void stillLife(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    wash(canvas, size, [tone(-20, 0.35, 0.3), tone(-10, 0.45, 0.42)]);
    canvas
      ..drawRect(
        Rect.fromLTRB(0, h * 0.62, w, h),
        fill(const Color(0xFF3E5F87)),
      )
      ..drawPath(
        Path()
          ..moveTo(w * 0.1, h * 0.62)
          ..lineTo(w * 0.3, h)
          ..lineTo(w * 0.42, h)
          ..lineTo(w * 0.26, h * 0.62)
          ..close(),
        fill(const Color(0xFF5E80A8)),
      );
    final r = size.shortestSide * 0.13;
    for (final (i, x) in [0.26, 0.5, 0.73].indexed) {
      final base = Offset(w * x, h * (0.7 + (i == 1 ? 0.06 : 0)));
      final pear = Path()
        ..moveTo(base.dx, base.dy - r * 2.1)
        ..cubicTo(
          base.dx + r * 0.7,
          base.dy - r * 1.8,
          base.dx + r * 0.5,
          base.dy - r,
          base.dx + r,
          base.dy - r * 0.3,
        )
        ..arcToPoint(
          Offset(base.dx - r, base.dy - r * 0.3),
          radius: Radius.circular(r),
        )
        ..cubicTo(
          base.dx - r * 0.5,
          base.dy - r,
          base.dx - r * 0.7,
          base.dy - r * 1.8,
          base.dx,
          base.dy - r * 2.1,
        );
      canvas
        ..drawOval(
          Rect.fromCenter(
            center: base.translate(r * 0.4, r * 0.65),
            width: r * 2.6,
            height: r * 0.5,
          ),
          fill(Colors.black.withValues(alpha: 0.25)),
        )
        ..drawPath(pear, fill(tone(i * 14 - 6, 0.95, 0.5)))
        ..drawCircle(
          base.translate(-r * 0.35, -r * 0.5),
          r * 0.24,
          fill(tone(20, 0.9, 0.78)),
        )
        ..drawLine(
          base.translate(0, -r * 2.05),
          base.translate(r * 0.15, -r * 2.5),
          Paint()
            ..color = const Color(0xFF3B2A18)
            ..strokeWidth = r * 0.12,
        );
    }
  }
}

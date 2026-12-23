part of 'venue_art.dart';

extension _ScenesWithAView on _Brush {
  void counter() {
    wall(tone(0.12), tone(0.2));
    // Shelf with cups and bottles.
    rect(-1.6, 0.42, 3.2, 0.014, const Color(0xFF8A5A34));
    for (var i = 0; i < 22; i++) {
      final x = -1.5 + i * 0.14;
      i % 3 == 0
          ? rect(
              x,
              0.3,
              0.045,
              0.12,
              i.isEven ? const Color(0xFFD9CDB8) : const Color(0xFF53725B),
              0.015,
            )
          : rect(
              x,
              0.375,
              0.06,
              0.045,
              i.isEven ? const Color(0xFFC98C4F) : const Color(0xFFE8DCC6),
              0.012,
            );
    }
    light(0, 0.55, 0.9, 0.3);
    // Counter.
    rect(-1.6, 0.62, 3.2, 0.045, const Color(0xFFC98E52));
    rect(-1.6, 0.665, 3.2, 0.2, const Color(0xFF5B3A24));
    floor(0.86, tone(0.09));
    for (final x in const [-0.96, -0.6, -0.24, 0.12, 0.48, 0.84]) {
      canvas
        ..drawOval(
          box(x - 0.01, 0.585, 0.14, 0.045),
          fill(const Color(0xFFF4EDE0)),
        )
        ..drawOval(
          box(x + 0.02, 0.59, 0.08, 0.022),
          fill(const Color(0xFFE2744F)),
        );
      rect(x, 0.75, 0.12, 0.03, const Color(0xFFD9A05B), 0.012);
      for (final leg in const [0.02, 0.1]) {
        canvas.drawLine(
          at(x + leg, 0.78),
          at(x + leg + (leg > 0.05 ? 0.015 : -0.015), 0.96),
          line(const Color(0xFF2B1C14), 0.012),
        );
      }
    }
    // Curtain and lanterns.
    rect(-1.6, 0.03, 3.2, 0.018, const Color(0xFF8A5A34));
    for (var i = 0; i < 7; i++) {
      final x = -0.77 + i * 0.22;
      rect(x, 0.045, 0.21, 0.17, tone(0.36), 0.004);
      canvas.drawCircle(
        at(x + 0.105, 0.13),
        0.034 * h,
        line(const Color(0xCCFFFFFF), 0.008),
      );
    }
    for (final x in const [-1.05, 1.05]) {
      light(x, 0.24, 0.34, 0.7);
      canvas
        ..drawLine(
          at(x, 0.03),
          at(x, 0.14),
          line(const Color(0xFF1B1310), 0.006),
        )
        ..drawOval(
          box(x - 0.085, 0.14, 0.17, 0.2),
          fill(const Color(0xFFE8583A)),
        );
      for (var i = 1; i < 5; i++) {
        canvas.drawLine(
          at(x - 0.07, 0.14 + i * 0.04),
          at(x + 0.07, 0.14 + i * 0.04),
          line(const Color(0x55FFE3B0), 0.005),
        );
      }
    }
  }

  void harbour() {
    wall(tone(0.16), tone(0.3));
    // Panorama window.
    final view = box(-1.1, 0.1, 2.2, 0.54);
    canvas.drawRect(
      view,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF26365C), Color(0xFFC77A6B), Color(0xFFF2B27A)],
          stops: [0, 0.75, 1],
        ).createShader(view),
    );
    canvas.drawCircle(at(0.42, 0.26), 0.06 * h, fill(const Color(0xFFFFEFCB)));
    rect(-1.1, 0.49, 2.2, 0.15, const Color(0xFF33476B));
    for (var i = 0; i < 9; i++) {
      canvas.drawLine(
        at(0.3 + (i % 3) * 0.03, 0.505 + i * 0.015),
        at(0.5 + (i % 4) * 0.03, 0.505 + i * 0.015),
        line(const Color(0x66FFE1AE), 0.005),
      );
    }
    for (final (x, scale) in const [(-0.7, 1.0), (-0.28, 0.65), (0.76, 0.8)]) {
      canvas
        ..drawPath(
          Path()
            ..moveTo(mid + (x - 0.1 * scale) * h, 0.485 * h)
            ..lineTo(mid + (x + 0.1 * scale) * h, 0.485 * h)
            ..lineTo(mid + (x + 0.07 * scale) * h, (0.485 + 0.035 * scale) * h)
            ..lineTo(mid + (x - 0.07 * scale) * h, (0.485 + 0.035 * scale) * h)
            ..close(),
          fill(const Color(0xFF1B2238)),
        )
        ..drawPath(
          Path()
            ..moveTo(mid + x * h, (0.475 - 0.2 * scale) * h)
            ..lineTo(mid + (x + 0.08 * scale) * h, 0.475 * h)
            ..lineTo(mid + x * h, 0.475 * h)
            ..close(),
          fill(const Color(0xFFF3E6D2)),
        );
    }
    for (final x in const [-1.12, -0.38, 0.36, 1.08]) {
      rect(x, 0.1, 0.028, 0.54, const Color(0xFF241A17));
    }
    for (final y in const [0.09, 0.63]) {
      rect(-1.14, y, 2.28, 0.028, const Color(0xFF241A17));
    }
    floor(0.86, tone(0.12));
    lamp(-0.56, 0.12);
    lamp(0.56, 0.12);
    table(-0.56, 0.72, 0.34);
    table(0.56, 0.72, 0.34);
  }

  void greenhouse(int seed) {
    wall(const Color(0xFF20384A), const Color(0xFF7FA08A));
    final frame = line(const Color(0xFFF1EFE6), 0.012);
    canvas
      ..drawLine(at(-1.5, 0.5), at(0, 0.05), frame)
      ..drawLine(at(1.5, 0.5), at(0, 0.05), frame);
    for (var i = -6; i <= 6; i++) {
      final x = i * 0.24;
      canvas.drawLine(at(x, 0.05 + x.abs() * 0.3), at(x, 0.84), frame);
    }
    canvas.drawLine(at(-1.6, 0.44), at(1.6, 0.44), frame);
    floor(0.84, const Color(0xFF6B4E38));
    // String lights.
    for (final (from, to) in const [(-1.2, 0.0), (0.0, 1.2)]) {
      canvas.drawPath(
        Path()
          ..moveTo(mid + from * h, 0.24 * h)
          ..quadraticBezierTo(
            mid + (from + to) / 2 * h,
            0.42 * h,
            mid + to * h,
            0.24 * h,
          ),
        line(const Color(0x99000000), 0.004),
      );
      for (var i = 1; i < 8; i++) {
        final t = i / 8;
        final x = from + (to - from) * t;
        final y = 0.24 + 0.36 * t * (1 - t);
        light(x, y + 0.01, 0.07, 0.8);
        canvas.drawCircle(at(x, y + 0.01), 0.012 * h, fill(_glow));
      }
    }
    table(0, 0.7, 0.44);
    final random = math.Random(seed);
    for (final side in const [-1.0, 1.0]) {
      for (var i = 0; i < 26; i++) {
        final x = side * (0.42 + random.nextDouble() * 1.1);
        final y = 0.5 + random.nextDouble() * 0.36;
        final length = 0.09 + random.nextDouble() * 0.11;
        final angle = -math.pi / 2 + (random.nextDouble() - 0.5) * 1.9;
        canvas
          ..save()
          ..translate(mid + x * h, y * h)
          ..rotate(angle)
          ..drawPath(
            Path()
              ..moveTo(0, 0)
              ..quadraticBezierTo(length * h / 2, -0.045 * h, length * h, 0)
              ..quadraticBezierTo(length * h / 2, 0.045 * h, 0, 0),
            fill(
              const [
                Color(0xFF2F6B45),
                Color(0xFF4C8C57),
                Color(0xFF7BAA62),
                Color(0xFF265539),
              ][i % 4],
            ),
          )
          ..restore();
      }
      for (final x in const [0.62, 1.0]) {
        rect(side * x - 0.08, 0.84, 0.16, 0.12, const Color(0xFFB5623E), 0.015);
      }
    }
  }
}

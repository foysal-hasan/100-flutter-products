part of 'venue_art.dart';

extension _OldTownScenes on _Brush {
  void bistro() {
    wall(tone(0.13), tone(0.24));
    floor(0.84, tone(0.11));
    // Glowing shop window.
    light(-0.12, 0.5, 0.75, 0.32);
    rect(-0.66, 0.3, 0.86, 0.5, const Color(0xFF2A1B15), 0.01);
    final window = box(-0.63, 0.33, 0.8, 0.44);
    canvas.drawRect(
      window,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE0A3), Color(0xFFE79B4B)],
        ).createShader(window),
    );
    for (final (x, height) in const [
      (-0.5, 0.2),
      (-0.36, 0.17),
      (-0.14, 0.22),
      (0.02, 0.18),
    ]) {
      canvas.drawCircle(
        at(x, 0.77 - height),
        0.035 * h,
        fill(const Color(0x99542A18)),
      );
      rect(
        x - 0.05,
        0.81 - height,
        0.1,
        height - 0.04,
        const Color(0x99542A18),
        0.03,
      );
    }
    for (final x in const [-0.365, -0.1]) {
      rect(x, 0.33, 0.012, 0.44, const Color(0xFF2A1B15));
    }
    rect(-0.63, 0.47, 0.8, 0.01, const Color(0xFF2A1B15));
    // Door.
    rect(0.28, 0.32, 0.27, 0.52, const Color(0xFF2A1B15), 0.01);
    rect(0.31, 0.35, 0.21, 0.3, const Color(0xFFF3B765));
    rect(0.31, 0.68, 0.21, 0.13, tone(0.3));
    canvas.drawCircle(at(0.5, 0.66), 0.012 * h, fill(_glow));
    // Striped awning.
    const stripes = 14;
    for (var i = 0; i < stripes; i++) {
      final left = -0.7 + i * 0.1;
      final stripe = i.isEven ? tone(0.42) : const Color(0xFFFBF1E1);
      canvas.drawPath(
        Path()
          ..moveTo(mid + (left + 0.03) * h, 0.17 * h)
          ..lineTo(mid + (left + 0.13) * h, 0.17 * h)
          ..lineTo(mid + (left + 0.1) * h, 0.31 * h)
          ..arcToPoint(at(left, 0.31), radius: Radius.circular(0.05 * h))
          ..close(),
        fill(stripe),
      );
    }
    table(-0.78, 0.72, 0.2);
    table(0.84, 0.72, 0.2);
  }

  void arches() {
    wall(tone(0.3), tone(0.42));
    floor(0.8, tone(0.2));
    for (final x in const [-1.35, -0.72, -0.24, 0.24, 0.72, 1.35]) {
      canvas.drawPath(
        Path()
          ..moveTo(mid + (x - 0.19) * h, 0.8 * h)
          ..lineTo(mid + (x - 0.19) * h, 0.4 * h)
          ..arcToPoint(at(x + 0.19, 0.4), radius: Radius.circular(0.19 * h))
          ..lineTo(mid + (x + 0.19) * h, 0.8 * h)
          ..close(),
        fill(tone(0.62, 0.9)),
      );
      light(x, 0.62, 0.3, 0.35);
      rect(x - 0.13, 0.55, 0.26, 0.012, tone(0.36));
      for (var i = 0; i < 5; i++) {
        final bottle = x - 0.11 + i * 0.05;
        rect(
          bottle,
          0.46 + (i % 2) * 0.012,
          0.024,
          0.09,
          i.isEven ? const Color(0xFF3C5B3A) : const Color(0xFF6E2B2B),
          0.008,
        );
        rect(
          bottle + 0.007,
          0.43 + (i % 2) * 0.012,
          0.01,
          0.04,
          const Color(0xFF2B2320),
        );
      }
    }
    for (final x in const [-0.96, -0.48, 0.0, 0.48, 0.96]) {
      lamp(x, 0.14);
    }
    table(-0.6, 0.72, 0.36);
    table(0.6, 0.72, 0.36);
    table(0, 0.78, 0.3);
  }
}

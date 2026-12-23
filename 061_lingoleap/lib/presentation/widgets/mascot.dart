import 'dart:math' as math;

import 'package:lingoleap/core/core.dart';

enum Mood { happy, cheering, sad, thinking }

/// Lupo, the frog who guides the learner.
class Mascot extends StatelessWidget {
  const Mascot({super.key, this.size = 96, this.mood = Mood.happy});

  final double size;
  final Mood mood;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Lupo the frog',
    child: CustomPaint(size: Size.square(size), painter: _FrogPainter(mood)),
  );
}

class _FrogPainter extends CustomPainter {
  const _FrogPainter(this.mood);

  final Mood mood;

  static const _skin = Color(0xFF3CCB6C);
  static const _shade = Color(0xFF239A4D);
  static const _belly = Color(0xFFD8F7C8);
  static const _ink = Color(0xFF10301D);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.scale(s);
    Paint fill(Color color) => Paint()..color = color;
    Rect oval(double x, double y, double w, double h) =>
        Rect.fromCenter(center: Offset(x, y), width: w, height: h);
    final lift = mood == Mood.cheering ? 1.0 : 0.0;

    // Legs and body.
    canvas
      ..drawOval(oval(24, 86, 30, 18), fill(_shade))
      ..drawOval(oval(76, 86, 30, 18), fill(_shade))
      ..drawOval(oval(50, 74, 52, 44), fill(_skin))
      ..drawOval(oval(50, 79, 34, 30), fill(_belly))
      ..drawOval(oval(34, 94, 20, 8), fill(_skin))
      ..drawOval(oval(66, 94, 20, 8), fill(_skin));

    // Arms.
    final arm = Paint()
      ..color = _skin
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(Offset(27, 68), Offset(13, 78 - 26 * lift), arm)
      ..drawLine(Offset(73, 68), Offset(87, 78 - 26 * lift), arm);

    // Head and eyes.
    canvas
      ..drawCircle(const Offset(29, 24), 16, fill(_skin))
      ..drawCircle(const Offset(71, 24), 16, fill(_skin))
      ..drawOval(oval(50, 43, 78, 46), fill(_skin))
      ..drawOval(oval(19, 48, 10, 6), fill(const Color(0xFFFF9FA5)))
      ..drawOval(oval(81, 48, 10, 6), fill(const Color(0xFFFF9FA5)));
    final look = mood == Mood.thinking ? const Offset(3, -4) : Offset.zero;
    for (final x in const [29.0, 71.0]) {
      final eye = Offset(x, 24);
      canvas
        ..drawCircle(eye, 11, fill(Colors.white))
        ..drawCircle(eye + look, 6, fill(_ink))
        ..drawCircle(eye + look + const Offset(2, -2), 2, fill(Colors.white));
      if (mood == Mood.sad) {
        canvas.drawArc(
          Rect.fromCircle(center: eye, radius: 12),
          math.pi,
          math.pi,
          true,
          fill(_shade),
        );
      }
    }

    // Mouth.
    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    switch (mood) {
      case Mood.cheering:
        canvas
          ..drawArc(oval(50, 46, 36, 26), 0, math.pi, true, fill(_ink))
          ..drawOval(oval(50, 55, 16, 6), fill(const Color(0xFFFF7C84)));
      case Mood.sad:
        canvas.drawArc(oval(50, 58, 24, 14), math.pi, math.pi, false, line);
      case Mood.thinking:
        canvas.drawLine(const Offset(44, 52), const Offset(60, 49), line);
      case Mood.happy:
        canvas.drawArc(oval(50, 45, 38, 18), 0.2, math.pi - 0.4, false, line);
    }
  }

  @override
  bool shouldRepaint(_FrogPainter old) => old.mood != mood;
}

/// Mascot with something to say.
class MascotSays extends StatelessWidget {
  const MascotSays(
    this.message, {
    super.key,
    this.mood = Mood.happy,
    this.size = 84,
    this.child,
  });

  final String message;
  final Mood mood;
  final double size;

  /// Extra content inside the bubble.
  final Widget? child;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Mascot(size: size, mood: mood),
      const SizedBox(width: 6),
      CustomPaint(
        size: const Size(10, 18),
        painter: _TailPainter(
          context.colors.surfaceContainerLow,
          context.colors.outlineVariant,
        ),
      ),
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.colors.outlineVariant, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message, style: context.text.titleMedium),
              ?child,
            ],
          ),
        ),
      ),
    ],
  );
}

class _TailPainter extends CustomPainter {
  const _TailPainter(this.color, this.border);

  final Color color;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width + 2, 0)
      ..lineTo(0, size.height / 2)
      ..lineTo(size.width + 2, size.height);
    canvas
      ..drawPath(path, Paint()..color = color)
      ..drawPath(
        path,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_TailPainter old) =>
      old.color != color || old.border != border;
}

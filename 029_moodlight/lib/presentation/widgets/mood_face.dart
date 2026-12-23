import 'package:moodlight/core/core.dart';

import '../../domain/mood_entry.dart';
import 'mood_context.dart';

/// Drawn face whose eyes and mouth follow the mood.
class MoodFace extends StatelessWidget {
  const MoodFace(this.mood, {super.key, this.size = 48, this.isFaded = false});

  final Mood mood;
  final double size;
  final bool isFaded;

  @override
  Widget build(BuildContext context) => Semantics(
    label: mood.label,
    child: AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: isFaded ? 0.35 : 1,
      child: CustomPaint(
        size: Size.square(size),
        painter: MoodFacePainter(mood, context.moodColor(mood)),
      ),
    ),
  );
}

class MoodFacePainter extends CustomPainter {
  const MoodFacePainter(this.mood, this.color);

  final Mood mood;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    const ink = Color(0xFF3A2233);
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5;
    final dot = Paint()..color = ink;
    canvas
      ..drawCircle(const Offset(50, 50), 50, Paint()..color = color)
      ..drawCircle(
        const Offset(36, 30),
        22,
        Paint()..color = Colors.white.withValues(alpha: 0.14),
      );
    void arc(Offset center, double width, double lift) => canvas.drawPath(
      Path()
        ..moveTo(center.dx - width / 2, center.dy)
        ..quadraticBezierTo(
          center.dx,
          center.dy + lift,
          center.dx + width / 2,
          center.dy,
        ),
      stroke,
    );
    switch (mood) {
      case Mood.awful:
        canvas
          ..drawLine(const Offset(28, 37), const Offset(40, 43), stroke)
          ..drawLine(const Offset(72, 37), const Offset(60, 43), stroke);
        arc(const Offset(50, 73), 32, -20);
      case Mood.low:
        canvas
          ..drawCircle(const Offset(35, 43), 5, dot)
          ..drawCircle(const Offset(65, 43), 5, dot);
        arc(const Offset(50, 69), 28, -11);
      case Mood.okay:
        canvas
          ..drawCircle(const Offset(35, 42), 5, dot)
          ..drawCircle(const Offset(65, 42), 5, dot)
          ..drawLine(const Offset(37, 65), const Offset(63, 65), stroke);
      case Mood.good:
        canvas
          ..drawCircle(const Offset(35, 42), 5, dot)
          ..drawCircle(const Offset(65, 42), 5, dot);
        arc(const Offset(50, 60), 34, 18);
      case Mood.great:
        arc(const Offset(35, 43), 14, -13);
        arc(const Offset(65, 43), 14, -13);
        canvas.drawPath(
          Path()
            ..moveTo(31, 57)
            ..quadraticBezierTo(50, 62, 69, 57)
            ..quadraticBezierTo(66, 79, 50, 79)
            ..quadraticBezierTo(34, 79, 31, 57)
            ..close(),
          dot,
        );
    }
  }

  @override
  bool shouldRepaint(MoodFacePainter old) =>
      old.mood != mood || old.color != color;
}

/// Row of the five moods to choose from.
class MoodPicker extends StatelessWidget {
  const MoodPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    this.size = 52,
  });

  final Mood? selected;
  final ValueChanged<Mood> onSelected;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final mood in Mood.values)
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => onSelected(mood),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  AnimatedScale(
                    duration: const Duration(milliseconds: 180),
                    scale: mood == selected ? 1.12 : 1,
                    child: MoodFace(
                      mood,
                      size: size,
                      isFaded: selected != null && mood != selected,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(mood.label, style: context.text.labelMedium),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

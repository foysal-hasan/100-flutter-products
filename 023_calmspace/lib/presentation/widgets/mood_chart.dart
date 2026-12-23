import 'package:calmspace/core/core.dart';

import 'mood_style.dart';

/// One face-coloured dot per day at its mood height, linked where known.
class MoodChart extends StatelessWidget {
  const MoodChart(this.days, {super.key});

  final List<(DateTime, double?)> days;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Semantics(
        label: 'Mood chart for ${days.length} days',
        child: CustomPaint(
          size: const Size(double.infinity, 130),
          painter: _MoodPainter([
            for (final d in days) d.$2,
          ], context.colors.outlineVariant),
        ),
      ),
      const SizedBox(height: Gap.sm),
      Row(
        children: [
          for (final (i, (day, _)) in days.indexed)
            Expanded(
              child: Text(
                i.isEven ? '' : '${day.day}',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.visible,
                softWrap: false,
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    ],
  );
}

class _MoodPainter extends CustomPainter {
  const _MoodPainter(this.levels, this.line);

  final List<double?> levels;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final guide = Paint()
      ..color = line
      ..strokeWidth = 1;
    double y(double level) =>
        size.height - 10 - (level - 1) / 4 * (size.height - 20);
    for (var level = 1; level <= 5; level++) {
      canvas.drawLine(
        Offset(0, y(level.toDouble())),
        Offset(size.width, y(level.toDouble())),
        guide,
      );
    }
    final step = size.width / levels.length;
    Offset? previous;
    final link = Paint()
      ..color = levelColor(2).withValues(alpha: 0.5)
      ..strokeWidth = 2;
    final points = <(Offset, double)>[];
    for (final (i, level) in levels.indexed) {
      if (level == null) continue;
      final point = Offset(step * (i + 0.5), y(level));
      if (previous != null) canvas.drawLine(previous, point, link);
      points.add((point, level));
      previous = point;
    }
    for (final (point, level) in points) {
      canvas.drawCircle(
        point,
        7,
        Paint()..color = levelColor(level.round().clamp(1, 5)),
      );
    }
  }

  @override
  bool shouldRepaint(_MoodPainter old) =>
      old.levels != levels || old.line != line;
}

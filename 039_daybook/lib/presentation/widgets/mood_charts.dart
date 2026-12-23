import 'package:daybook/core/core.dart';

import '../../domain/diary_entry.dart';
import '../diary_context.dart';

/// Mood of consecutive entries as a line with faces on the scale.
class MoodTrend extends StatelessWidget {
  const MoodTrend({super.key, required this.entries});

  /// Rated entries, oldest first.
  final List<DiaryEntry> entries;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      children: [
        SizedBox(
          height: 120,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final mood in Mood.values.reversed)
                Icon(moodIcons[mood], size: 18, color: moodColors[mood]),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: [
              CustomPaint(
                size: const Size(double.infinity, 120),
                painter: _TrendPainter(
                  [for (final e in entries) e.mood!],
                  context.colors.outlineVariant,
                  context.colors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final e in [entries.first, entries.last])
                    Text(
                      Fmt.dayMonth(e.date),
                      style: context.text.labelSmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Fixed scale from awful to great, so equal moods always sit at one height.
class _TrendPainter extends CustomPainter {
  const _TrendPainter(this.moods, this.grid, this.line);

  final List<Mood> moods;
  final Color grid;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    double y(Mood m) => 9 + (4 - m.index) * (size.height - 18) / 4;
    double x(int i) => 5 + i * (size.width - 10) / (moods.length - 1);
    for (final m in Mood.values) {
      canvas.drawLine(
        Offset(0, y(m)),
        Offset(size.width, y(m)),
        Paint()..color = grid,
      );
    }
    final path = Path()..moveTo(x(0), y(moods.first));
    for (var i = 1; i < moods.length; i++) {
      final mid = (x(i - 1) + x(i)) / 2;
      path.cubicTo(mid, y(moods[i - 1]), mid, y(moods[i]), x(i), y(moods[i]));
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    for (final (i, m) in moods.indexed) {
      canvas.drawCircle(
        Offset(x(i), y(m)),
        4.5,
        Paint()..color = moodColors[m]!,
      );
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.moods != moods || old.line != line;
}

/// Average mood per weekday, Monday first.
class WeekdayMoods extends StatelessWidget {
  const WeekdayMoods({super.key, required this.scores});

  final List<double?> scores;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final (i, score) in scores.indexed)
          Column(
            spacing: 6,
            children: [
              Icon(
                score == null
                    ? Icons.remove_rounded
                    : moodIcons[Mood.values[score.round() - 1]],
                size: 30,
                color: score == null
                    ? context.colors.outlineVariant
                    : moodColor(score),
              ),
              Text(
                Fmt.pattern('EEE', DateTime(2024, 1, i + 1)),
                style: context.text.labelSmall,
              ),
            ],
          ),
      ],
    ),
  );
}

/// Tags ranked by how their days compare with the average mood.
class TagMoods extends StatelessWidget {
  const TagMoods({super.key, required this.tags, required this.onTag});

  final List<(String, double)> tags;
  final ValueChanged<String> onTag;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) {
      return const AppCard(
        child: Text(
          'Tag at least three entries the same way to see a pattern.',
        ),
      );
    }
    final largest = tags
        .map((t) => t.$2.abs())
        .fold<double>(0.1, (a, b) => a > b ? a : b);
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          for (final (tag, effect) in tags)
            InkWell(
              onTap: () => onTag(tag),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 84,
                      child: Text(
                        '#$tag',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall,
                      ),
                    ),
                    Expanded(child: _EffectBar(share: effect / largest)),
                    SizedBox(
                      width: 46,
                      child: Text(
                        '${effect >= 0 ? '+' : ''}${effect.toStringAsFixed(1)}',
                        textAlign: TextAlign.end,
                        style: context.text.labelLarge,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Bar that grows right for positive and left for negative [share], -1 to 1.
class _EffectBar extends StatelessWidget {
  const _EffectBar({required this.share});

  final double share;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final half = constraints.maxWidth / 2;
      final width = half * share.abs();
      return SizedBox(
        height: 12,
        child: Stack(
          children: [
            Positioned(
              left: half - 0.5,
              top: 0,
              bottom: 0,
              child: Container(width: 1, color: context.colors.outline),
            ),
            Positioned(
              left: share >= 0 ? half : half - width,
              width: width,
              top: 1,
              bottom: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: share >= 0
                      ? moodColors[Mood.great]
                      : moodColors[Mood.low],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

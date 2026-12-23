import 'package:wordsmith/core/core.dart';

import '../../domain/progress.dart';

/// Calendar grid of answers per day, one column per week.
class Heatmap extends StatelessWidget {
  const Heatmap({
    super.key,
    required this.now,
    required this.answers,
    required this.goal,
    this.weeks = 12,
  });

  final DateTime now;

  /// Answers by [StudyDay.idOf].
  final Map<String, int> answers;
  final int goal;
  final int weeks;

  @override
  Widget build(BuildContext context) {
    final monday = DateTime(
      now.year,
      now.month,
      now.day - now.weekday + 1 - (weeks - 1) * 7,
    );
    final label = context.text.labelSmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: weeks / 7,
          child: Row(
            children: [
              for (var w = 0; w < weeks; w++)
                Expanded(
                  child: Column(
                    children: [
                      for (var d = 0; d < 7; d++)
                        Expanded(
                          child: _Cell(
                            date: DateTime(
                              monday.year,
                              monday.month,
                              monday.day + w * 7 + d,
                            ),
                            now: now,
                            answers: answers,
                            goal: goal,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(child: Text(Fmt.pattern('MMMM', monday), style: label)),
            Text('darker is closer to your goal', style: label),
          ],
        ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.date,
    required this.now,
    required this.answers,
    required this.goal,
  });

  final DateTime date;
  final DateTime now;
  final Map<String, int> answers;
  final int goal;

  @override
  Widget build(BuildContext context) {
    if (date.isAfter(now)) return const SizedBox.expand();
    final count = answers[StudyDay.idOf(date)] ?? 0;
    final level = count == 0 ? 0.0 : (count / goal).clamp(0.25, 1.0);
    return Tooltip(
      message: '${Fmt.weekday(date)}: $count answers',
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          color: count == 0
              ? context.colors.onSurface.withValues(alpha: 0.07)
              : context.colors.primary.withValues(alpha: level),
          border: date.isSameDay(now)
              ? Border.all(color: context.colors.onSurface, width: 1.5)
              : null,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

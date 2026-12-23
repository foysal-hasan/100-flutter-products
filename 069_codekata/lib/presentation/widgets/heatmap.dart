import 'package:codekata/core/core.dart';

import '../../domain/progress.dart';

/// Points per day, one column per week.
class Heatmap extends StatelessWidget {
  const Heatmap({
    super.key,
    required this.now,
    required this.points,
    required this.color,
    this.weeks = 14,
  });

  final DateTime now;

  /// Points by [PracticeDay.idOf].
  final Map<String, int> points;
  final Color color;
  final int weeks;

  @override
  Widget build(BuildContext context) {
    final monday = DateTime(
      now.year,
      now.month,
      now.day - now.weekday + 1 - (weeks - 1) * 7,
    );
    return AspectRatio(
      aspectRatio: weeks / 7,
      child: Row(
        children: [
          for (var w = 0; w < weeks; w++)
            Expanded(
              child: Column(
                children: [
                  for (var d = 0; d < 7; d++)
                    Expanded(
                      child: _cell(
                        context,
                        DateTime(
                          monday.year,
                          monday.month,
                          monday.day + w * 7 + d,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, DateTime day) {
    if (day.isAfter(now)) return const SizedBox.expand();
    final count = points[PracticeDay.idOf(day)] ?? 0;
    return Tooltip(
      message: '${Fmt.weekday(day)}: $count points',
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          color: count == 0
              ? context.colors.onSurface.withValues(alpha: 0.08)
              : color.withValues(alpha: (count / 40).clamp(0.3, 1.0)),
          border: day.isSameDay(now)
              ? Border.all(color: context.colors.onSurface, width: 1.4)
              : null,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

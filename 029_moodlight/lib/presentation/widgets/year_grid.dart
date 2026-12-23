import 'package:moodlight/core/core.dart';

import '../../domain/mood_entry.dart';
import '../pages/day_page.dart';
import 'mood_context.dart';

/// A year in pixels: months across, days down.
class YearGrid extends StatelessWidget {
  const YearGrid({super.key, required this.year, required this.days});

  final int year;
  final Map<DateTime, double> days;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(8, 14, 12, 12),
    child: Column(
      children: [
        Row(
          children: [
            const SizedBox(width: 24),
            for (final month in 'JFMAMJJASOND'.split(''))
              Expanded(
                child: Text(
                  month,
                  textAlign: TextAlign.center,
                  style: context.text.labelMedium,
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var day = 1; day <= 31; day++)
          Row(
            children: [
              SizedBox(
                width: 24,
                child: Text(
                  day == 1 || day % 5 == 0 ? '$day' : '',
                  textAlign: TextAlign.center,
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              for (var month = 1; month <= 12; month++)
                Expanded(
                  child: DateTime(year, month, day).month == month
                      ? _Pixel(
                          day: DateTime(year, month, day),
                          score: days[DateTime(year, month, day)],
                        )
                      : const SizedBox(height: 19),
                ),
            ],
          ),
      ],
    ),
  );
}

class _Pixel extends StatelessWidget {
  const _Pixel({required this.day, required this.score});

  final DateTime day;
  final double? score;

  @override
  Widget build(BuildContext context) {
    final mood = score == null ? null : Mood.ofScore(score!);
    return Semantics(
      label: '${Fmt.dayMonth(day)}: ${mood?.label ?? 'no entry'}',
      button: true,
      child: GestureDetector(
        onTap: day.isAfter(DateTime.now())
            ? null
            : () => context.push<void>(DayPage(day: day)),
        child: Container(
          height: 17,
          margin: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            color: mood == null
                ? context.colors.onSurface.withValues(alpha: 0.05)
                : context.moodColor(mood),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ),
    );
  }
}

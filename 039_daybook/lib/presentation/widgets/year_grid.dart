import 'package:daybook/core/core.dart';

import '../../domain/diary_entry.dart';
import '../../domain/writing_stats.dart';
import '../diary_context.dart';

/// Twelve columns of days, each square coloured by its mood.
class YearGrid extends StatelessWidget {
  const YearGrid({
    super.key,
    required this.year,
    required this.entries,
    required this.onDay,
  });

  final int year;
  final List<DiaryEntry> entries;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final byDay = <DateTime, List<DiaryEntry>>{};
    for (final e in entries.where((e) => e.date.year == year)) {
      byDay.putIfAbsent(e.date.dateOnly, () => []).add(e);
    }
    final label = context.text.labelSmall?.copyWith(
      fontSize: 10,
      letterSpacing: 0,
      color: context.colors.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${countLabel(byDay.length, 'day')} written in $year',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 20,
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  for (var d = 1; d <= 31; d++)
                    SizedBox(
                      height: 17,
                      child: d == 1 || d % 5 == 0
                          ? Text('$d', style: label)
                          : null,
                    ),
                ],
              ),
            ),
            for (var month = 1; month <= 12; month++)
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      height: 16,
                      child: Text(
                        Fmt.pattern('MMM', DateTime(year, month))[0],
                        style: label,
                      ),
                    ),
                    for (var d = 1; d <= DateTime(year, month + 1, 0).day; d++)
                      _Square(
                        entries: byDay[DateTime(year, month, d)],
                        onTap: () => onDay(DateTime(year, month, d)),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Square extends StatelessWidget {
  const _Square({required this.entries, required this.onTap});

  final List<DiaryEntry>? entries;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final own = entries;
    final mood = own == null ? null : averageMood(own);
    return GestureDetector(
      onTap: own == null ? null : onTap,
      child: Container(
        height: 15,
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          color: mood != null
              ? moodColor(mood)
              : context.colors.outlineVariant.withValues(
                  alpha: own == null ? 0.55 : 1,
                ),
        ),
      ),
    );
  }
}

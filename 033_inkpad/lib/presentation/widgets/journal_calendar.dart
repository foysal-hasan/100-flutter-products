import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';

/// Month grid where written days are filled, darker for longer entries.
class JournalCalendar extends StatelessWidget {
  const JournalCalendar({
    super.key,
    required this.month,
    required this.entries,
    required this.onDay,
    required this.onMonth,
  });

  final DateTime month;
  final Map<DateTime, Note> entries;
  final ValueChanged<DateTime> onDay;
  final ValueChanged<DateTime> onMonth;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCurrent = month.year == now.year && month.month == now.month;
    final offset = month.weekday - 1;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final rows = ((offset + days) / 7).ceil();
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  Fmt.pattern('MMMM y', month),
                  style: context.text.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Previous month',
                onPressed: () => onMonth(DateTime(month.year, month.month - 1)),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              IconButton(
                tooltip: 'Next month',
                onPressed: isCurrent
                    ? null
                    : () => onMonth(DateTime(month.year, month.month + 1)),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          for (var row = 0; row < rows; row++)
            Row(
              children: [
                for (var column = 0; column < 7; column++)
                  Expanded(
                    child: switch (row * 7 + column - offset + 1) {
                      final d when d < 1 || d > days => const SizedBox(),
                      final d => _DayCell(
                        day: DateTime(month.year, month.month, d),
                        entry: entries[DateTime(month.year, month.month, d)],
                        today: now.dateOnly,
                        onTap: onDay,
                      ),
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.entry,
    required this.today,
    required this.onTap,
  });

  final DateTime day;
  final Note? entry;
  final DateTime today;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final future = day.isAfter(today);
    final strength = entry == null
        ? 0.0
        : (0.3 + entry!.words / 40).clamp(0.3, 0.9);
    return Semantics(
      button: !future,
      label: '${Fmt.date(day)}, ${entry == null ? 'empty' : 'written'}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.all(2.5),
        child: InkWell(
          onTap: future ? null : () => onTap(day),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: strength),
              borderRadius: BorderRadius.circular(10),
              border: day == today
                  ? Border.all(color: context.colors.primary, width: 2)
                  : null,
            ),
            child: Text(
              '${day.day}',
              style: context.text.labelLarge?.copyWith(
                color: context.colors.onSurface.withValues(
                  alpha: future ? 0.3 : 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

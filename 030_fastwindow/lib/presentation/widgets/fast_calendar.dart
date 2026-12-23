import 'package:fastwindow/core/core.dart';

import '../../domain/fast.dart';
import '../pages/diary_page.dart';

/// Month with a ring per day a fast ended.
class FastCalendar extends StatefulWidget {
  const FastCalendar({super.key, required this.fasts});

  final List<Fast> fasts;

  @override
  State<FastCalendar> createState() => _FastCalendarState();
}

class _FastCalendarState extends State<FastCalendar> {
  int _back = 0;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final month = DateTime(now.year, now.month - _back);
    final lead = month.weekday - 1;
    final count = DateTime(month.year, month.month + 1, 0).day;
    final ended = {
      for (final f in widget.fasts)
        if (f.end case final end?) end.dateOnly: f,
    };
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  Fmt.pattern('MMMM y', month),
                  style: context.text.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Previous month',
                onPressed: _back < 36 ? () => setState(() => _back++) : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              IconButton(
                tooltip: 'Next month',
                onPressed: _back > 0 ? () => setState(() => _back--) : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          Row(
            children: [
              for (final name in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (var row = 0; row * 7 < lead + count; row++)
            Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: switch (row * 7 + col - lead + 1) {
                      final day when day >= 1 && day <= count => _Day(
                        day: DateTime(month.year, month.month, day),
                        fast: ended[DateTime(month.year, month.month, day)],
                      ),
                      _ => const SizedBox(height: 44),
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.fast});

  final DateTime day;
  final Fast? fast;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isFuture = day.isAfter(now);
    final label = Text(
      '${day.day}',
      style: context.text.labelMedium?.copyWith(
        color: isFuture ? context.colors.outline : null,
        fontWeight: day.isSameDay(now) ? FontWeight.w800 : null,
      ),
    );
    final current = fast;
    return InkResponse(
      onTap: isFuture ? null : () => context.push<void>(DiaryPage(day: day)),
      radius: 24,
      child: SizedBox(
        height: 44,
        child: Center(
          child: current == null
              ? label
              : ProgressRing(
                  value: current.progress(current.end!),
                  size: 36,
                  thickness: 4,
                  color: current.reachedGoal(current.end!)
                      ? context.colors.tertiary
                      : context.colors.primary,
                  child: label,
                ),
        ),
      ),
    );
  }
}

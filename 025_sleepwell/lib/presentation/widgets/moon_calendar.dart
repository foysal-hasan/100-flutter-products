import 'package:sleepwell/core/core.dart';

import '../../domain/night.dart';
import 'moon.dart';

/// Month grid where each night shows as a moon lit by its score.
class MoonCalendar extends StatefulWidget {
  const MoonCalendar({
    super.key,
    required this.nights,
    required this.goalHours,
    required this.onNight,
  });

  final List<Night> nights;
  final double goalHours;
  final ValueChanged<Night> onNight;

  @override
  State<MoonCalendar> createState() => _MoonCalendarState();
}

class _MoonCalendarState extends State<MoonCalendar> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _move(int by) =>
      setState(() => _month = DateTime(_month.year, _month.month + by));

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final offset = _month.weekday - 1;
    final byDay = {for (final n in widget.nights) n.wakeTime.dateOnly: n};
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Previous month',
                onPressed: () => _move(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  Fmt.pattern('MMMM y', _month),
                  textAlign: TextAlign.center,
                  style: context.text.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Next month',
                onPressed: _month.isBefore(DateTime(now.year, now.month))
                    ? () => _move(1)
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          Row(
            children: [
              for (final letter in 'MTWTFSS'.split(''))
                Expanded(
                  child: Text(
                    letter,
                    textAlign: TextAlign.center,
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var row = 0; row * 7 < offset + days; row++)
            Row(
              children: [
                for (var column = 0; column < 7; column++)
                  Expanded(
                    child: _cell(row * 7 + column - offset + 1, days, byDay),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cell(int number, int days, Map<DateTime, Night> byDay) {
    if (number < 1 || number > days) return const SizedBox(height: 50);
    final day = DateTime(_month.year, _month.month, number);
    final night = byDay[day];
    final isToday = day.isSameDay(DateTime.now());
    return InkResponse(
      radius: 26,
      onTap: night == null ? null : () => widget.onNight(night),
      child: SizedBox(
        height: 50,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (night == null)
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: context.colors.outlineVariant,
                    shape: BoxShape.circle,
                  ),
                ),
              )
            else
              Semantics(
                label: 'Score ${night.scoreFor(widget.goalHours)}',
                child: Moon.score(night.scoreFor(widget.goalHours), size: 26),
              ),
            const SizedBox(height: 2),
            Text(
              '$number',
              style: context.text.labelSmall?.copyWith(
                fontWeight: isToday ? FontWeight.w800 : null,
                color: isToday
                    ? context.colors.primary
                    : context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

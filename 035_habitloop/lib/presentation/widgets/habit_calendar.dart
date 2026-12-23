import 'package:habitloop/core/core.dart';

import '../../domain/habit.dart';
import 'habit_visuals.dart';
import 'log_sheet.dart';

/// Month view of one habit. Past days open the log sheet.
class HabitCalendar extends StatefulWidget {
  const HabitCalendar({super.key, required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  State<HabitCalendar> createState() => _HabitCalendarState();
}

class _HabitCalendarState extends State<HabitCalendar> {
  late DateTime _month = DateTime(widget.today.year, widget.today.month);

  bool _sameMonth(DateTime day) =>
      day.year == _month.year && day.month == _month.month;

  void _move(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final offset = _month.weekday - 1;
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final pauses = context.pauses;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  Fmt.pattern('MMMM y', _month),
                  style: context.text.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Previous month',
                onPressed: _sameMonth(widget.habit.createdAt)
                    ? null
                    : () => _move(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              IconButton(
                tooltip: 'Next month',
                onPressed: _sameMonth(widget.today) ? null : () => _move(1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          for (var row = 0; row * 7 < offset + days; row++)
            Row(
              children: [
                for (var column = 0; column < 7; column++)
                  Expanded(
                    child: switch (row * 7 + column - offset + 1) {
                      final d when d < 1 || d > days => const SizedBox(),
                      final d => _Day(
                        habit: widget.habit,
                        day: DateTime(_month.year, _month.month, d),
                        today: widget.today,
                        pauses: pauses,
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

class _Day extends StatelessWidget {
  const _Day({
    required this.habit,
    required this.day,
    required this.today,
    required this.pauses,
  });

  final Habit habit;
  final DateTime day;
  final DateTime today;
  final List<Pause> pauses;

  @override
  Widget build(BuildContext context) {
    final color = Color(habit.color);
    final outside =
        day.isAfter(today) || day.isBefore(habit.createdAt.dateOnly);
    final status = habit.statusOn(day, today, pauses);
    final done = status == DayStatus.done;
    final missed = status == DayStatus.missed;
    return Semantics(
      button: !outside,
      label: '${Fmt.date(day)}, ${status.name}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.all(2.5),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: outside ? null : () => showLogSheet(context, habit, day),
          child: Container(
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done
                  ? color
                  : missed
                  ? color.withValues(alpha: 0.12)
                  : null,
              border: day == today
                  ? Border.all(color: color, width: 2)
                  : status == DayStatus.skipped
                  ? Border.all(color: context.colors.outline)
                  : null,
            ),
            child: Text(
              '${day.day}',
              style: context.text.labelLarge?.copyWith(
                color: done
                    ? Colors.white
                    : context.colors.onSurface.withValues(
                        alpha: outside ? 0.3 : 1,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

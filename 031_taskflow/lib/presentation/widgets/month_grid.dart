import 'package:taskflow/core/core.dart';

import '../../domain/planning.dart';
import '../../domain/task.dart';

/// Month calendar shaded by planned work.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.month,
    required this.selected,
    required this.tasks,
    required this.capacity,
    required this.weekStartsMonday,
    required this.onSelect,
    required this.onMonth,
  });

  final DateTime month;
  final DateTime selected;
  final List<Task> tasks;
  final int capacity;
  final bool weekStartsMonday;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<DateTime> onMonth;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final offset = weekStartsMonday
        ? month.weekday - 1
        : month.weekday % DateTime.daysPerWeek;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final rows = ((offset + days) / 7).ceil();
    DateTime cell(int index) =>
        DateTime(month.year, month.month, index - offset + 1);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 4),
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
                onPressed: () => onMonth(DateTime(month.year, month.month + 1)),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    Fmt.pattern(
                      'EEEEE',
                      DateTime(2024, 1, (weekStartsMonday ? 1 : 7) + i),
                    ),
                    textAlign: TextAlign.center,
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (var row = 0; row < rows; row++)
            Row(
              children: [
                for (var column = 0; column < 7; column++)
                  Expanded(
                    child: _Cell(
                      day: cell(row * 7 + column),
                      inMonth: cell(row * 7 + column).month == month.month,
                      isToday: cell(row * 7 + column).isSameDay(now),
                      isSelected: cell(row * 7 + column).isSameDay(selected),
                      load: Workload.of(
                        tasks,
                        cell(row * 7 + column),
                        now,
                        capacity,
                      ),
                      open: tasks
                          .where(
                            (t) =>
                                !t.isDone && t.isDueOn(cell(row * 7 + column)),
                          )
                          .length,
                      onTap: () => onSelect(cell(row * 7 + column)),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.day,
    required this.inMonth,
    required this.isToday,
    required this.isSelected,
    required this.load,
    required this.open,
    required this.onTap,
  });

  final DateTime day;
  final bool inMonth;
  final bool isToday;
  final bool isSelected;
  final Workload load;
  final int open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = load.isOverbooked ? colors.error : colors.primary;
    final text = isSelected
        ? colors.onPrimary
        : isToday
        ? colors.primary
        : colors.onSurface.withValues(alpha: inMonth ? 1 : 0.35);
    return Semantics(
      button: true,
      selected: isSelected,
      label: '${Fmt.date(day)}, $open open',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 42,
          margin: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(
            color: isSelected ? colors.primary : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${day.day}',
                style: context.text.bodyMedium?.copyWith(
                  color: text,
                  fontWeight: isToday || isSelected
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  for (var i = 0; i < open.clamp(0, 3); i++)
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? colors.onPrimary : tone,
                      ),
                    ),
                  if (open == 0) const SizedBox(height: 5),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

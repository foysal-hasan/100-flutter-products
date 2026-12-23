import 'package:meetcircle/core/core.dart';

import '../../domain/meetup.dart';
import '../cubits/meet_settings_cubit.dart';
import 'cover_art.dart';

/// Month calendar with a coloured dot for each event.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.month,
    required this.selected,
    required this.events,
    required this.onMove,
    required this.onSelected,
  });

  final DateTime month;
  final DateTime? selected;
  final List<Meetup> events;
  final ValueChanged<int> onMove;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final monday = context.select(
      (MeetSettingsCubit c) => c.state.startsOnMonday,
    );
    final first = DateTime(month.year, month.month);
    final lead = monday ? first.weekday - 1 : first.weekday % 7;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final names = monday
        ? const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
        : const ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    final rows = ((lead + days) / 7).ceil();
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Previous month',
              onPressed: () => onMove(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                Fmt.pattern('MMMM y', month),
                textAlign: TextAlign.center,
                style: context.text.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Next month',
              onPressed: () => onMove(1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        Row(
          children: [
            for (final name in names)
              Expanded(
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  style: context.text.labelMedium?.copyWith(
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
                Expanded(child: _cell(row * 7 + column - lead + 1, days)),
            ],
          ),
      ],
    );
  }

  Widget _cell(int number, int days) {
    if (number < 1 || number > days) return const SizedBox(height: 44);
    final day = DateTime(month.year, month.month, number);
    return _DayCell(
      day: day,
      isSelected: selected != null && day.isSameDay(selected!),
      events: events.where((e) => e.startsAt.isSameDay(day)).toList(),
      onTap: () => onSelected(day),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isSelected,
    required this.events,
    required this.onTap,
  });

  final DateTime day;
  final bool isSelected;
  final List<Meetup> events;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isToday = day.isSameDay(DateTime.now());
    return Semantics(
      selected: isSelected,
      label: '${Fmt.dayMonth(day)}, ${events.length} events',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          height: 44,
          child: Column(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? context.colors.primary : null,
                  border: isToday
                      ? Border.all(color: context.colors.primary, width: 1.5)
                      : null,
                ),
                child: Text(
                  '${day.day}',
                  style: context.text.bodyMedium?.copyWith(
                    fontWeight: events.isEmpty ? null : FontWeight.w700,
                    color: isSelected ? context.colors.onPrimary : null,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 3,
                children: [
                  for (final event in events.take(3))
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: event.isCancelled
                            ? context.colors.outline
                            : event.category.color,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

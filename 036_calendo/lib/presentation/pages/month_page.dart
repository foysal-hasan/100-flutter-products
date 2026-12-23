import 'package:calendo/core/core.dart';

import '../../domain/event.dart';
import '../../domain/recurrence.dart';
import '../../domain/timeline.dart';
import '../calendar_context.dart';
import '../cubits/selected_day_cubit.dart';
import '../widgets/event_widgets.dart';
import 'search_page.dart';

class MonthPage extends StatelessWidget {
  const MonthPage({super.key});

  Future<void> _jump(BuildContext context, DateTime day) async {
    final cubit = context.read<SelectedDayCubit>();
    final picked = await showDatePicker(
      context: context,
      initialDate: day,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) cubit.select(picked);
  }

  @override
  Widget build(BuildContext context) {
    final day = context.watch<SelectedDayCubit>().state;
    final cubit = context.read<SelectedDayCubit>();
    final grid = monthGrid(day, weekStart: context.prefs.weekStart);
    final events = context.occurrences(grid.first, addDays(grid.last, 1));
    final selected = eventsOn(day, events);
    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _jump(context, day),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  Fmt.pattern('MMMM y', day),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(Icons.arrow_drop_down_rounded),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Search events',
            onPressed: () => context.push<void>(const SearchPage()),
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            tooltip: 'Go to today',
            onPressed: cubit.today,
            icon: const Icon(Icons.today_rounded),
          ),
        ],
      ),
      floatingActionButton: const AddEventButton(tag: 'month_add'),
      body: CollectionView<CalendarEvent>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            _MonthGrid(days: grid, selected: day, events: events),
            Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${relativeDay(day)}, ${Fmt.dayMonth(day)}',
                      style: context.text.titleLarge?.copyWith(fontSize: 18),
                    ),
                  ),
                  Text(
                    selected.length == 1
                        ? '1 event'
                        : '${selected.length} events',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (selected.isEmpty)
              AppCard(
                child: Text(
                  'Nothing planned. Enjoy the open day.',
                  style: context.text.bodyMedium,
                ),
              ),
            for (final e in selected) EventRow(event: e, siblings: selected),
          ],
        ),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.days,
    required this.selected,
    required this.events,
  });

  final List<DateTime> days;
  final DateTime selected;
  final List<CalendarEvent> events;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onHorizontalDragEnd: (d) {
      final velocity = d.primaryVelocity ?? 0;
      if (velocity != 0) {
        context.read<SelectedDayCubit>().shiftMonths(velocity < 0 ? 1 : -1);
      }
    },
    child: AppCard(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 6),
      child: Column(
        children: [
          Row(
            children: [
              for (final day in days.take(7))
                Expanded(
                  child: Text(
                    weekdayNames[day.weekday - 1],
                    textAlign: TextAlign.center,
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: 54,
            ),
            children: [
              for (final day in days)
                _DayCell(
                  day: day,
                  selected: day.isSameDay(selected),
                  inMonth: day.month == selected.month,
                  events: eventsOn(day, events),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.inMonth,
    required this.events,
  });

  final DateTime day;
  final bool selected;
  final bool inMonth;
  final List<CalendarEvent> events;

  @override
  Widget build(BuildContext context) {
    final isToday = day.isSameDay(DateTime.now());
    final color = selected
        ? context.colors.onPrimary
        : isToday
        ? context.colors.primary
        : context.colors.onSurface;
    return Semantics(
      label: '${Fmt.date(day)}, ${events.length} events',
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.read<SelectedDayCubit>().select(day),
        child: Opacity(
          opacity: inMonth ? 1 : 0.36,
          child: Column(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? context.colors.primary
                      : isToday
                      ? context.colors.primary.withValues(alpha: 0.12)
                      : null,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${day.day}',
                  style: context.text.titleSmall?.copyWith(color: color),
                ),
              ),
              const SizedBox(height: 3),
              for (final e in events.take(3))
                Container(
                  height: 4,
                  margin: const EdgeInsets.fromLTRB(5, 0, 5, 1.5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: context
                        .calendarColor(e.calendarId)
                        .withValues(alpha: e.isBusy || e.allDay ? 1 : 0.35),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

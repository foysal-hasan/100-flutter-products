import 'package:calendo/core/core.dart';

import '../../domain/event.dart';
import '../../domain/timeline.dart';
import '../calendar_context.dart';
import '../cubits/selected_day_cubit.dart';
import '../widgets/event_widgets.dart';
import '../widgets/time_grid.dart';

enum _Span {
  day('Day', 1),
  threeDays('3 days', 3),
  week('Week', 7);

  const _Span(this.label, this.days);

  final String label;
  final int days;
}

/// Hour-by-hour view of one, three or seven days.
class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  _Span _span = _Span.day;

  @override
  Widget build(BuildContext context) {
    final selected = context.watch<SelectedDayCubit>().state;
    final cubit = context.read<SelectedDayCubit>();
    final first = _span == _Span.week
        ? startOfWeek(selected, weekStart: context.prefs.weekStart)
        : selected;
    final days = [for (var i = 0; i < _span.days; i++) addDays(first, i)];
    final events = context.occurrences(first, addDays(days.last, 1));
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _span == _Span.day
              ? Fmt.pattern('EEE, d MMM', selected)
              : '${Fmt.dayMonth(first)} – ${Fmt.dayMonth(days.last)}',
        ),
        actions: [
          IconButton(
            tooltip: 'Earlier',
            onPressed: () => cubit.shiftDays(-_span.days),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          IconButton(
            tooltip: 'Go to today',
            onPressed: cubit.today,
            icon: const Icon(Icons.today_rounded),
          ),
          IconButton(
            tooltip: 'Later',
            onPressed: () => cubit.shiftDays(_span.days),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
      floatingActionButton: const AddEventButton(tag: 'schedule_add'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<_Span>(
                showSelectedIcon: false,
                segments: [
                  for (final span in _Span.values)
                    ButtonSegment(value: span, label: Text(span.label)),
                ],
                selected: {_span},
                onSelectionChanged: (s) => setState(() => _span = s.first),
              ),
            ),
          ),
          if (_span != _Span.day) _DayHeadings(days: days),
          _AllDayStrip(days: days, events: events),
          const Divider(),
          Expanded(
            child: CollectionView<CalendarEvent>(
              builder: (context, _) => TimeGrid(days: days, events: events),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayHeadings extends StatelessWidget {
  const _DayHeadings({required this.days});

  final List<DateTime> days;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: TimeGrid.gutter, right: 8, bottom: 6),
    child: Row(
      children: [
        for (final day in days)
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => context.read<SelectedDayCubit>().select(day),
              child: Column(
                children: [
                  Text(
                    Fmt.pattern('EEE', day),
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '${day.day}',
                    style: context.text.titleMedium?.copyWith(
                      color: day.isSameDay(DateTime.now())
                          ? context.colors.primary
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class _AllDayStrip extends StatelessWidget {
  const _AllDayStrip({required this.days, required this.events});

  final List<DateTime> days;
  final List<CalendarEvent> events;

  @override
  Widget build(BuildContext context) {
    final allDay = events.where((e) => e.allDay).toList();
    if (allDay.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(
        left: TimeGrid.gutter,
        right: 8,
        bottom: 6,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final day in days)
            Expanded(
              child: Column(
                children: [
                  for (final e in eventsOn(day, allDay))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(1, 0, 3, 3),
                      child: EventBlock(event: e, height: 24),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

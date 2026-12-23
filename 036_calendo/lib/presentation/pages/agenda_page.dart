import 'package:calendo/core/core.dart';

import '../../domain/event.dart';
import '../../domain/timeline.dart';
import '../calendar_context.dart';
import '../widgets/event_widgets.dart';
import 'search_page.dart';

/// The coming weeks as a list. Loads four more weeks at a time.
class AgendaPage extends StatefulWidget {
  const AgendaPage({super.key});

  @override
  State<AgendaPage> createState() => _AgendaPageState();
}

class _AgendaPageState extends State<AgendaPage> {
  int _weeks = 4;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().dateOnly;
    final to = addDays(today, _weeks * 7);
    final events = context.occurrences(today, to);
    final days = [
      for (var day = today; day.isBefore(to); day = addDays(day, 1))
        if (day == today || eventsOn(day, events).isNotEmpty) day,
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agenda'),
        actions: [
          IconButton(
            tooltip: 'Search events',
            onPressed: () => context.push<void>(const SearchPage()),
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      floatingActionButton: const AddEventButton(tag: 'agenda_add'),
      body: CollectionView<CalendarEvent>(
        builder: (context, _) => ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          itemCount: days.length + 1,
          itemBuilder: (context, i) => i == days.length
              ? TextButton(
                  onPressed: () => setState(() => _weeks += 4),
                  child: Text('Show events after ${Fmt.dayMonth(to)}'),
                )
              : _AgendaDay(day: days[i], events: eventsOn(days[i], events)),
        ),
      ),
    );
  }
}

class _AgendaDay extends StatelessWidget {
  const _AgendaDay({required this.day, required this.events});

  final DateTime day;
  final List<CalendarEvent> events;

  @override
  Widget build(BuildContext context) {
    final isToday = day.isSameDay(DateTime.now());
    final now = DateTime.now();
    final nextIndex = isToday
        ? events.indexWhere((e) => !e.allDay && e.end.isAfter(now))
        : -1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Column(
              children: [
                Text(
                  Fmt.pattern('EEE', day),
                  style: context.text.labelSmall?.copyWith(
                    color: isToday
                        ? context.colors.primary
                        : context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isToday ? context.colors.primary : null,
                  ),
                  child: Text(
                    '${day.day}',
                    style: context.text.titleLarge?.copyWith(
                      fontSize: 18,
                      color: isToday ? context.colors.onPrimary : null,
                    ),
                  ),
                ),
                if (day.day == 1 || isToday)
                  Text(Fmt.pattern('MMM', day), style: context.text.labelSmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              children: [
                if (events.isEmpty)
                  const AppCard(child: Text('No events today')),
                for (final (i, e) in events.indexed) ...[
                  if (i == nextIndex) const _NowMarker(),
                  EventRow(event: e, siblings: events),
                ],
                if (isToday && events.isNotEmpty && nextIndex < 0)
                  const _NowMarker(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NowMarker extends StatelessWidget {
  const _NowMarker();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      spacing: 6,
      children: [
        Text(
          'Now ${context.clock(DateTime.now())}',
          style: context.text.labelSmall?.copyWith(color: context.colors.error),
        ),
        Expanded(child: Divider(color: context.colors.error, thickness: 1.5)),
      ],
    ),
  );
}

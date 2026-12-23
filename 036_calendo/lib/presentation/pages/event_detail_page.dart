import 'package:calendo/core/core.dart';

import '../../domain/event.dart';
import '../../domain/event_template.dart';
import '../../domain/timeline.dart';
import '../calendar_context.dart';
import '../event_actions.dart';
import '../widgets/event_widgets.dart';
import '../widgets/guest_section.dart';
import 'calendar_detail_page.dart';
import 'event_editor_page.dart';

/// One occurrence of an event. Follows the event when an edit moves it or
/// splits it off its series.
class EventDetailPage extends StatefulWidget {
  const EventDetailPage({
    super.key,
    required this.eventId,
    required this.start,
  });

  final String eventId;
  final DateTime start;

  @override
  State<EventDetailPage> createState() => _EventDetailPageState();
}

class _EventDetailPageState extends State<EventDetailPage> {
  late String _id = widget.eventId;
  late DateTime _start = widget.start;

  Future<void> _edit(CalendarEvent series) async {
    final saved = await context.push<CalendarEvent>(
      EventEditorPage.edit(series: series, occurrence: _start),
    );
    if (saved == null || !mounted) return;
    setState(() {
      _id = saved.id;
      _start = saved.start;
    });
  }

  Future<void> _delete(CalendarEvent series) async {
    final deleted = await deleteEvent(context, series, _start);
    if (deleted && mounted) context.pop();
  }

  void _duplicate(CalendarEvent event) => context.push<void>(
    EventEditorPage(
      draft: event.copyWith(
        id: '',
        start: addDays(
          event.start,
          7,
        ).copyWith(hour: event.start.hour, minute: event.start.minute),
        end: addDays(
          event.end,
          7,
        ).copyWith(hour: event.end.hour, minute: event.end.minute),
      ),
    ),
  );

  void _saveTemplate(CalendarEvent event) {
    context.read<CollectionCubit<EventTemplate>>().add(
      EventTemplate.fromEvent(event, newId()),
    );
    context.toast('Saved to your templates');
  }

  @override
  Widget build(BuildContext context) {
    final series = context.watch<CollectionCubit<CalendarEvent>>().byId(_id);
    if (series == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy_rounded,
          title: 'This event was deleted',
        ),
      );
    }
    final event = series.at(_start);
    final calendar = context.watch<CollectionCubit<EventCalendar>>().byId(
      event.calendarId,
    );
    final day = _start.dateOnly;
    final conflicts = conflictsFor(
      event,
      context.occurrences(day, addDays(event.lastDay, 1)),
    );
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (!event.isInvitation)
            IconButton(
              tooltip: 'Edit event',
              onPressed: () => _edit(series),
              icon: const Icon(Icons.edit_outlined),
            ),
          IconButton(
            tooltip: 'Delete event',
            onPressed: () => _delete(series),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'More actions',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () => _duplicate(event),
                child: const Text('Duplicate next week'),
              ),
              PopupMenuItem(
                value: () => _saveTemplate(event),
                child: const Text('Save as template'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _Header(event: event, calendar: calendar),
          const SizedBox(height: 14),
          InfoRow(
            icon: Icons.schedule_rounded,
            title: event.allDay && event.dayCount > 1
                ? context.span(event)
                : Fmt.pattern('EEEE, d MMMM y', event.start),
            subtitle: event.allDay
                ? minutesLabel(event.dayCount * 1440)
                : '${context.span(event)} (${minutesLabel(event.duration.inMinutes)})',
          ),
          if (event.recurrence.repeats)
            InfoRow(
              icon: Icons.repeat_rounded,
              title: event.recurrence.describe(series.start),
              subtitle: series.excluded.isEmpty
                  ? null
                  : '${series.excluded.length} skipped or changed',
            ),
          if (event.location.isNotEmpty)
            InfoRow(icon: Icons.place_outlined, title: event.location),
          if (event.reminders.isNotEmpty)
            InfoRow(
              icon: Icons.notifications_none_rounded,
              title: '${event.reminders.map(minutesLabel).join(', ')} before',
            ),
          if (event.notes.isNotEmpty)
            InfoRow(icon: Icons.notes_rounded, title: event.notes),
          if (event.isInvitation) ReplyCard(series: series),
          if (event.guests.isNotEmpty || event.isInvitation)
            GuestSection(event: event),
          if (conflicts.isNotEmpty) ...[
            const SectionHeader('Overlaps'),
            for (final c in conflicts) EventRow(event: c),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.event, required this.calendar});

  final CalendarEvent event;
  final EventCalendar? calendar;

  @override
  Widget build(BuildContext context) {
    final color = context.calendarColor(event.calendarId);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          color.withValues(alpha: 0.12),
          context.colors.surface,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: InkWell(
                  onTap: calendar == null
                      ? null
                      : () => context.push<void>(
                          CalendarDetailPage(calendarId: calendar!.id),
                        ),
                  child: Pill(calendar?.name ?? 'Calendar', color: color),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Pill(
                  _timing(event),
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            event.title,
            style: context.text.headlineSmall?.copyWith(
              decoration: event.response == Rsvp.declined
                  ? TextDecoration.lineThrough
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  static String _timing(CalendarEvent event) {
    final now = DateTime.now();
    if (!event.end.isAfter(now)) return 'Finished';
    if (!event.start.isAfter(now)) return 'Happening now';
    final minutes = event.start.difference(now).inMinutes;
    if (minutes < 60) return 'In $minutes min';
    final days = daysBetween(now, event.start);
    if (days == 0) return 'In ${minutes ~/ 60} h';
    return days == 1 ? 'Tomorrow' : 'In $days days';
  }
}

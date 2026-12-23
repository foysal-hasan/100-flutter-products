import 'package:calendo/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/event.dart';
import '../../domain/ics.dart';
import '../../domain/series.dart';
import '../calendar_context.dart';
import '../widgets/calendar_form.dart';
import '../widgets/event_widgets.dart';
import 'import_page.dart';

/// Upcoming events of one calendar, with import, export and deletion.
class CalendarDetailPage extends StatelessWidget {
  const CalendarDetailPage({super.key, required this.calendarId});

  final String calendarId;

  Future<void> _export(
    BuildContext context,
    EventCalendar calendar,
    List<CalendarEvent> entries,
  ) async {
    await Clipboard.setData(ClipboardData(text: toIcs(calendar, entries)));
    if (context.mounted) {
      context.toast('${entries.length} entries copied as iCalendar');
    }
  }

  /// Deleting a calendar with entries requires choosing where they go.
  Future<void> _delete(
    BuildContext context,
    EventCalendar calendar,
    List<CalendarEvent> entries,
  ) async {
    final calendars = context.read<CollectionCubit<EventCalendar>>();
    final events = context.read<CollectionCubit<CalendarEvent>>();
    final others = calendars.items.where((c) => c.id != calendarId).toList();
    if (others.isEmpty) {
      return context.toast('Keep at least one calendar');
    }
    String? target;
    if (entries.isNotEmpty) {
      target = await context.sheet<String>(
        (context) => _MoveSheet(count: entries.length, calendars: others),
      );
      if (target == null) return;
    } else if (!await context.confirm(
      title: 'Delete ${calendar.name}?',
      action: 'Delete',
    )) {
      return;
    }
    for (final e in entries) {
      if (!await events.update(e.copyWith(calendarId: target))) return;
    }
    if (context.mounted) context.pop();
    await calendars.remove(calendarId);
  }

  @override
  Widget build(BuildContext context) {
    final calendar = context.watch<CollectionCubit<EventCalendar>>().byId(
      calendarId,
    );
    if (calendar == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.layers_clear_outlined,
          title: 'This calendar was deleted',
        ),
      );
    }
    final entries = context
        .watch<CollectionCubit<CalendarEvent>>()
        .state
        .items
        .where((e) => e.calendarId == calendarId)
        .toList();
    final now = DateTime.now();
    final upcoming = occurrencesBetween(
      entries,
      now,
      addDays(now, 60),
    ).where((e) => e.end.isAfter(now)).toList();
    final color = Color(calendar.color);
    return Scaffold(
      appBar: AppBar(
        title: Text(calendar.name),
        actions: [
          IconButton(
            tooltip: 'Edit calendar',
            onPressed: () =>
                context.sheet<void>((_) => CalendarForm(calendar: calendar)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete calendar',
            onPressed: () => _delete(context, calendar, entries),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                _Figure(value: '${entries.length}', label: 'entries'),
                _Figure(
                  value: '${entries.where((e) => e.recurrence.repeats).length}',
                  label: 'repeating',
                ),
                _Figure(value: '${upcoming.length}', label: 'next 60 days'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: entries.isEmpty
                      ? null
                      : () => _export(context, calendar, entries),
                  icon: const Icon(Icons.upload_rounded),
                  label: const Text('Export'),
                ),
              ),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      context.push<void>(ImportPage(calendarId: calendarId)),
                  icon: const Icon(Icons.download_rounded),
                  label: const Text('Import'),
                ),
              ),
            ],
          ),
          const SectionHeader('Upcoming'),
          if (upcoming.isEmpty)
            const AppCard(child: Text('Nothing in the next 60 days')),
          for (final e in upcoming) EventRow(event: e, showDate: true),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: context.text.headlineSmall?.copyWith(color: Colors.white),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(color: Colors.white),
        ),
      ],
    ),
  );
}

class _MoveSheet extends StatelessWidget {
  const _MoveSheet({required this.count, required this.calendars});

  final int count;
  final List<EventCalendar> calendars;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Move $count entries to', style: context.text.titleLarge),
      const SizedBox(height: 4),
      Text(
        'The calendar is deleted once its entries have moved.',
        style: context.text.bodyMedium,
      ),
      const SizedBox(height: 8),
      for (final c in calendars)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.circle, color: Color(c.color)),
          title: Text(c.name),
          onTap: () => context.pop(c.id),
        ),
    ],
  );
}

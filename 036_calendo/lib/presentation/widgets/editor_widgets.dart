import 'package:calendo/core/core.dart';

import '../../domain/event.dart';
import '../../domain/timeline.dart';
import '../calendar_context.dart';

/// Calendar choice as coloured chips.
class CalendarPicker extends StatelessWidget {
  const CalendarPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final calendars = context
        .watch<CollectionCubit<EventCalendar>>()
        .state
        .items;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final c in calendars)
          ChoiceChip(
            selected: c.id == selected,
            selectedColor: Color(c.color).withValues(alpha: 0.16),
            side: BorderSide(
              color: c.id == selected
                  ? Color(c.color)
                  : context.colors.outlineVariant,
            ),
            avatar: Icon(Icons.circle, size: 12, color: Color(c.color)),
            label: Text(
              c.name,
              style: TextStyle(color: context.colors.onSurface),
            ),
            onSelected: (_) => onSelected(c.id),
          ),
      ],
    );
  }
}

/// All-day switch with start and end pickers.
class EventTimeCard extends StatelessWidget {
  const EventTimeCard({
    super.key,
    required this.event,
    required this.onAllDay,
    required this.onStart,
    required this.onEnd,
    this.onFindTime,
  });

  final CalendarEvent event;
  final ValueChanged<bool> onAllDay;
  final ValueChanged<DateTime> onStart;
  final ValueChanged<DateTime> onEnd;
  final VoidCallback? onFindTime;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
    child: Column(
      children: [
        Row(
          children: [
            Icon(
              Icons.schedule_rounded,
              size: 22,
              color: context.colors.onSurfaceVariant,
            ),
            const SizedBox(width: 14),
            Expanded(child: Text('All day', style: context.text.bodyLarge)),
            Switch(value: event.allDay, onChanged: onAllDay),
          ],
        ),
        const Divider(height: 12),
        _Moment(
          label: 'Starts',
          value: event.start,
          showTime: !event.allDay,
          onChanged: onStart,
        ),
        _Moment(
          label: 'Ends',
          value: event.allDay ? event.lastDay : event.end,
          showTime: !event.allDay,
          onChanged: (value) =>
              onEnd(event.allDay ? addDays(value.dateOnly, 1) : value),
        ),
        if (onFindTime != null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onFindTime,
              icon: const Icon(Icons.auto_awesome_rounded, size: 18),
              label: const Text('Find a free time'),
            ),
          ),
      ],
    ),
  );
}

class _Moment extends StatelessWidget {
  const _Moment({
    required this.label,
    required this.value,
    required this.showTime,
    required this.onChanged,
  });

  final String label;
  final DateTime value;
  final bool showTime;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pickDate(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: value,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      onChanged(
        DateTime(date.year, date.month, date.day, value.hour, value.minute),
      );
    }
  }

  Future<void> _pickTime(BuildContext context) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(value),
    );
    if (time != null) {
      onChanged(
        DateTime(value.year, value.month, value.day, time.hour, time.minute),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ),
      TextButton(
        onPressed: () => _pickDate(context),
        child: Text(Fmt.weekday(value)),
      ),
      if (showTime)
        TextButton(
          onPressed: () => _pickTime(context),
          child: Text(context.clock(value)),
        ),
    ],
  );
}

/// Warns when [draft], or a later repeat of it, overlaps other events.
class ConflictBanner extends StatelessWidget {
  const ConflictBanner({super.key, required this.draft, required this.events});

  final CalendarEvent draft;
  final List<CalendarEvent> events;

  @override
  Widget build(BuildContext context) {
    final conflicts = seriesConflicts(draft, events);
    if (conflicts.isEmpty) return const SizedBox();
    final first = conflicts.entries.first;
    final names = first.value
        .map((e) => '${e.title} (${context.clock(e.start)})')
        .join(', ');
    final message = draft.recurrence.repeats
        ? '${conflicts.length} of the next repeats clash. '
              '${Fmt.weekday(first.key.start)}: $names'
        : 'Overlaps $names';
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colors.tertiary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: 10,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 20,
            color: context.colors.tertiary,
          ),
          Expanded(child: Text(message, style: context.text.bodyMedium)),
        ],
      ),
    );
  }
}

/// Multi-choice reminder sheet. Null means dismissed.
Future<List<int>?> showReminderSheet(
  BuildContext context,
  List<int> selected,
) => context.sheet<List<int>>((_) => _ReminderSheet(selected: selected));

class _ReminderSheet extends StatefulWidget {
  const _ReminderSheet({required this.selected});

  final List<int> selected;

  @override
  State<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<_ReminderSheet> {
  late final _selected = widget.selected.toSet();

  @override
  Widget build(BuildContext context) {
    final options = {
      0,
      5,
      10,
      30,
      60,
      120,
      1440,
      2880,
      10080,
      ..._selected,
    }.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Remind me', style: context.text.titleLarge),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final minutes in options)
              FilterChip(
                label: Text(
                  minutes == 0
                      ? 'At the start'
                      : '${minutesLabel(minutes)} before',
                  style: TextStyle(
                    color: _selected.contains(minutes)
                        ? context.colors.onPrimary
                        : context.colors.onSurface,
                  ),
                ),
                selected: _selected.contains(minutes),
                onSelected: (on) => setState(
                  () => on ? _selected.add(minutes) : _selected.remove(minutes),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => context.pop(_selected.toList()..sort()),
          child: Text(_selected.isEmpty ? 'No reminder' : 'Done'),
        ),
      ],
    );
  }
}

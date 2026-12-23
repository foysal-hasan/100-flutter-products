import 'package:calendo/core/core.dart';

import '../../domain/event.dart';
import '../../domain/recurrence.dart';
import '../../domain/series.dart';
import '../calendar_context.dart';
import '../event_actions.dart';
import '../widgets/editor_widgets.dart';
import '../widgets/event_widgets.dart';
import '../widgets/guest_sheet.dart';
import 'find_time_page.dart';
import 'repeat_page.dart';

/// Creates an event from [draft], or edits one occurrence of [series]. Pops
/// with the saved event.
class EventEditorPage extends StatefulWidget {
  const EventEditorPage({super.key, required this.draft, this.series});

  /// Edits the occurrence of [series] that starts at [occurrence].
  EventEditorPage.edit({
    super.key,
    required CalendarEvent this.series,
    required DateTime occurrence,
  }) : draft = series.at(occurrence);

  final CalendarEvent draft;
  final CalendarEvent? series;

  @override
  State<EventEditorPage> createState() => _EventEditorPageState();
}

class _EventEditorPageState extends State<EventEditorPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.draft.title);
  late final _location = TextEditingController(text: widget.draft.location);
  late final _notes = TextEditingController(text: widget.draft.notes);
  late CalendarEvent _event = widget.draft;

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _notes.dispose();
    super.dispose();
  }

  CalendarEvent get _draft => _event.copyWith(
    title: _title.text.trim(),
    location: _location.text.trim(),
    notes: _notes.text.trim(),
  );

  bool get _endsBeforeStart => !_event.end.isAfter(_event.start);

  void _set(CalendarEvent event) => setState(() => _event = event);

  /// Moves the start and keeps the length. A weekly rule that named only the
  /// old weekday follows the move.
  void _setStart(DateTime start) {
    var rule = _event.recurrence;
    if (rule.weekdays.length == 1) rule = rule.onWeekdays({start.weekday});
    _set(_event.at(start).copyWith(recurrence: rule));
  }

  void _setAllDay(bool allDay) {
    final start = _event.start;
    _set(
      allDay
          ? _event.copyWith(
              allDay: true,
              start: start.dateOnly,
              end: addDays(_event.lastDay, 1),
            )
          : _event.copyWith(
              allDay: false,
              start: DateTime(start.year, start.month, start.day, 9),
              end: DateTime(start.year, start.month, start.day, 10),
            ),
    );
  }

  Future<void> _editRepeat() async {
    final rule = await context.push<Recurrence>(
      RepeatPage(rule: _event.recurrence, start: _event.start),
    );
    if (rule == null || !mounted) return;
    final first = rule.repeats
        ? rule.starts(_event.start).firstOrNull
        : _event.start;
    _set(_event.at(first ?? _event.start).copyWith(recurrence: rule));
  }

  Future<void> _editReminders() async {
    final reminders = await showReminderSheet(context, _event.reminders);
    if (reminders != null && mounted) {
      _set(_event.copyWith(reminders: reminders));
    }
  }

  Future<void> _editGuests() async {
    final guests = await showGuestSheet(context, _event.guests);
    if (guests != null && mounted) _set(_event.copyWith(guests: guests));
  }

  Future<void> _findTime() async {
    final slot = await context.push<DateTime>(
      FindTimePage(
        guestIds: _event.guests.keys.toSet(),
        minutes: _event.allDay ? 60 : _event.duration.inMinutes,
        picking: true,
      ),
    );
    if (slot != null && mounted) _setStart(slot);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _endsBeforeStart) return;
    final cubit = context.read<CollectionCubit<CalendarEvent>>();
    final series = widget.series;
    final draft = _draft;
    if (series == null) {
      final event = draft.copyWith(id: newId());
      context.pop(event);
      await cubit.add(event);
      return;
    }
    var scope = EditScope.all;
    if (series.recurrence.repeats) {
      final choice = await askScope(context, verb: 'Edit');
      if (choice == null || !mounted) return;
      scope = choice;
    }
    final change = editOccurrence(
      series: series,
      occurrence: widget.draft.start,
      edited: draft,
      scope: scope,
      newId: newId(),
    );
    final saved = change.created.firstOrNull ?? change.after.first;
    context
      ..undoable('Event updated', () => commitChange(cubit, change.inverse))
      ..pop(saved.at(draft.start));
    await commitChange(cubit, change);
  }

  @override
  Widget build(BuildContext context) {
    final events = context.watch<CollectionCubit<CalendarEvent>>().state.items;
    final guests = _event.guests.keys.map(context.contactName).join(', ');
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.series == null ? 'New event' : 'Edit event'),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: _endsBeforeStart ? null : _save,
          child: const Text('Save event'),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextFormField(
              key: const ValueKey('title'),
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              style: context.text.titleLarge,
              decoration: const InputDecoration(hintText: 'Event title'),
              validator: (v) => Validators.required(v) == null
                  ? null
                  : 'Give the event a title',
            ),
            const SizedBox(height: 14),
            CalendarPicker(
              selected: _event.calendarId,
              onSelected: (id) => _set(_event.copyWith(calendarId: id)),
            ),
            const SizedBox(height: 14),
            EventTimeCard(
              event: _event,
              onAllDay: _setAllDay,
              onStart: _setStart,
              onEnd: (end) => _set(_event.copyWith(end: end)),
              onFindTime: _event.allDay ? null : _findTime,
            ),
            if (_endsBeforeStart)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'The event must end after it starts',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.error,
                  ),
                ),
              )
            else
              ConflictBanner(draft: _event, events: events),
            const SizedBox(height: 14),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Column(
                children: [
                  InfoRow(
                    icon: Icons.repeat_rounded,
                    title: 'Repeat',
                    subtitle: _event.recurrence.describe(_event.start),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _editRepeat,
                  ),
                  const Divider(),
                  InfoRow(
                    icon: Icons.notifications_none_rounded,
                    title: 'Reminders',
                    subtitle: _event.reminders.isEmpty
                        ? 'None'
                        : '${_event.reminders.map(minutesLabel).join(', ')} before',
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _editReminders,
                  ),
                  const Divider(),
                  InfoRow(
                    icon: Icons.group_outlined,
                    title: 'Guests',
                    subtitle: guests.isEmpty ? 'Nobody invited' : guests,
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _editGuests,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _location,
              decoration: const InputDecoration(
                labelText: 'Location',
                prefixIcon: Icon(Icons.place_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notes,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Notes',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

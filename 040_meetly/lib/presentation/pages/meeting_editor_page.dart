import 'package:meetly/core/core.dart';

import '../../domain/agenda_template.dart';
import '../../domain/meeting.dart';
import '../../domain/person.dart';
import '../../domain/scheduling.dart';
import '../cubits/prefs_cubit.dart';
import '../meeting_context.dart';
import '../widgets/people_widgets.dart';
import 'meeting_page.dart';

/// Schedules a meeting, optionally from [template], or edits [meeting].
class MeetingEditorPage extends StatefulWidget {
  const MeetingEditorPage({
    super.key,
    this.meeting,
    this.template,
    this.personId,
  });

  final Meeting? meeting;
  final AgendaTemplate? template;

  /// Invited to a new meeting from the start.
  final String? personId;

  @override
  State<MeetingEditorPage> createState() => _MeetingEditorPageState();
}

class _MeetingEditorPageState extends State<MeetingEditorPage> {
  final _form = GlobalKey<FormState>();
  late AgendaTemplate? _template = widget.template;
  late final _title = TextEditingController(
    text: widget.meeting?.title ?? widget.template?.name,
  );
  late final _purpose = TextEditingController(
    text: widget.meeting?.purpose ?? widget.template?.purpose,
  );
  late final _place = TextEditingController(text: widget.meeting?.place);
  late final _notes = TextEditingController(text: widget.meeting?.notes);
  late DateTime _start = widget.meeting?.start ?? _tomorrow();
  late int _minutes =
      widget.meeting?.minutes ??
      widget.template?.minutes ??
      context.read<PrefsCubit>().state.defaultMinutes;
  late final Set<String> _people = {
    ...?widget.meeting?.attendees,
    if (widget.meeting == null) ...{myId, ?widget.personId},
  };

  static DateTime _tomorrow() {
    final now = DateTime.now();
    return Cadence.week.from(DateTime(now.year, now.month, now.day - 6, 10));
  }

  @override
  void dispose() {
    for (final c in [_title, _purpose, _place, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    setState(
      () => _start = DateTime(
        date.year,
        date.month,
        date.day,
        _start.hour,
        _start.minute,
      ),
    );
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (time == null || !mounted) return;
    setState(
      () => _start = DateTime(
        _start.year,
        _start.month,
        _start.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Meeting _build() {
    final base =
        widget.meeting ??
        Meeting(
          id: newId(),
          title: '',
          start: _start,
          attendees: const [],
          agenda: _template?.agenda(newId) ?? const [],
        );
    return base.copyWith(
      title: _title.text.trim(),
      purpose: _purpose.text.trim(),
      place: _place.text.trim(),
      notes: _notes.text.trim(),
      start: _start,
      minutes: _minutes,
      attendees: _people.toList(),
    );
  }

  void _save() {
    if (!_form.currentState!.validate() || _people.length < 2) return;
    final cubit = context.meetingsCubit;
    final meeting = _build();
    if (widget.meeting != null) {
      cubit.update(meeting);
      context.pop();
      return;
    }
    cubit.add(meeting);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => MeetingPage(meetingId: meeting.id),
      ),
    );
  }

  void _pickTemplate(AgendaTemplate? template) => setState(() {
    _template = template;
    if (template == null) return;
    if (_title.text.isEmpty) _title.text = template.name;
    if (_purpose.text.isEmpty) _purpose.text = template.purpose;
    _minutes = template.minutes;
  });

  @override
  Widget build(BuildContext context) {
    final people = context.watchPeople();
    final templates = context
        .watch<CollectionCubit<AgendaTemplate>>()
        .state
        .items;
    final booked = clashes(_build(), context.watchMeetings());
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.meeting == null ? 'New meeting' : 'Edit meeting'),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: _people.length < 2 ? null : _save,
          child: Text(
            _people.length < 2 ? 'Invite at least one person' : 'Save meeting',
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            if (widget.meeting == null && templates.isNotEmpty) ...[
              ChoiceChips<AgendaTemplate?>(
                values: [null, ...templates],
                selected: _template,
                labelOf: (t) => t?.name ?? 'Blank',
                onSelected: _pickTemplate,
              ),
              const SizedBox(height: 14),
            ],
            TextFormField(
              key: const ValueKey('title'),
              controller: _title,
              validator: Validators.required,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _purpose,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'What should be true afterwards?',
              ),
            ),
            const SizedBox(height: 14),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.event_rounded, size: 18),
                    label: Text(Fmt.weekday(_start)),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.schedule_rounded, size: 18),
                  label: Text(Fmt.time(_start)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ChoiceChips<int>(
              values: {15, 30, 45, 60, 90, 120, _minutes}.toList()..sort(),
              selected: _minutes,
              labelOf: minutesLabel,
              onSelected: (m) => setState(() => _minutes = m),
            ),
            const SectionHeader('Who needs to be there?'),
            PeoplePicker(
              ids: [for (final p in people) p.id],
              selected: _people,
              onToggle: (id) => setState(
                () =>
                    _people.contains(id) ? _people.remove(id) : _people.add(id),
              ),
            ),
            for (final MapEntry(key: other, value: ids) in booked.entries)
              _ClashNote(other: other, ids: ids),
            const SizedBox(height: 18),
            TextFormField(
              controller: _place,
              decoration: const InputDecoration(
                labelText: 'Place or link',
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

class _ClashNote extends StatelessWidget {
  const _ClashNote({required this.other, required this.ids});

  final Meeting other;
  final List<String> ids;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: context.alert.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      spacing: 10,
      children: [
        Icon(Icons.warning_amber_rounded, color: context.alert),
        Expanded(
          child: Text(
            '${ids.map(context.shortName).join(', ')} already in '
            '${other.title}, ${timeSpan(other)}',
          ),
        ),
      ],
    ),
  );
}

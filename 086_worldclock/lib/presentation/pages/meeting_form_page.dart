import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import '../../domain/meeting.dart';
import '../../domain/person.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/attendee_strips.dart';
import '../widgets/common.dart';
import '../widgets/invitee_picker.dart';
import '../widgets/slot_suggestions.dart';

/// Plans a meeting, or edits [meeting] when given.
class MeetingFormPage extends StatefulWidget {
  const MeetingFormPage({super.key, this.meeting, this.invitees = const []});

  final Meeting? meeting;
  final List<String> invitees;

  @override
  State<MeetingFormPage> createState() => _MeetingFormPageState();
}

class _MeetingFormPageState extends State<MeetingFormPage> {
  static const _durations = [15, 30, 45, 60, 90, 120];

  final _form = GlobalKey<FormState>();
  late final Prefs _prefs = context.read<PrefsCubit>().state;
  late final _title = TextEditingController(text: widget.meeting?.title);
  late final _notes = TextEditingController(text: widget.meeting?.notes);
  late List<String> _invitees = widget.meeting?.personIds ?? widget.invitees;
  late int _duration = widget.meeting?.durationMinutes ?? 30;
  late MeetingRepeat _repeat = widget.meeting?.repeat ?? MeetingRepeat.none;
  late String _anchorId = widget.meeting?.anchorCityId ?? _prefs.home.id;
  late DateTime _start = _initialStart();

  /// The next occurrence when editing, or tomorrow's best slot when new.
  DateTime _initialStart() {
    final now = DateTime.now().toUtc();
    final meeting = widget.meeting;
    if (meeting != null) {
      return meeting.nextStart(catalogCity(meeting.anchorCityId), now) ??
          meeting.startUtc;
    }
    final tomorrow = _prefs.home.timeAt(now).add(const Duration(days: 1));
    return _rank(tomorrow).first.start;
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  List<Attendee> get _attendees {
    final cubit = context.read<CollectionCubit<Person>>();
    return [
      (person: _prefs.self, city: _prefs.home),
      for (final id in _invitees)
        if (cubit.byId(id) case final person?)
          (person: person, city: catalogCity(person.cityId)),
    ];
  }

  List<SlotScore> _rank(DateTime day) => rankSlots(
    people: _attendees,
    home: _prefs.home,
    day: day,
    duration: Duration(minutes: _duration),
    notBefore: DateTime.now().toUtc(),
  );

  Future<void> _pickDay() async {
    final local = _prefs.home.timeAt(_start);
    final now = DateTime.now();
    final initial = DateTime(local.year, local.month, local.day);
    final first = initial.isBefore(now.dateOnly) ? initial : now.dateOnly;
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    if (day == null || !mounted) return;
    _setLocal(day, local.hour * 60 + local.minute);
  }

  void _setLocal(DateTime day, int minute) => setState(
    () => _start = _prefs.home.toUtc(
      DateTime.utc(day.year, day.month, day.day, 0, minute),
    ),
  );

  Future<void> _editInvitees() async {
    final ids = await context.push<List<String>>(
      InviteePickerPage(selected: _invitees),
    );
    if (ids == null || !mounted) return;
    setState(() {
      _invitees = ids;
      if (!_attendees.any((a) => a.city.id == _anchorId)) {
        _anchorId = _prefs.home.id;
      }
    });
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final meeting = Meeting(
      id: widget.meeting?.id ?? newId(),
      title: _title.text.trim(),
      startUtc: _start,
      durationMinutes: _duration,
      anchorCityId: _anchorId,
      personIds: _invitees,
      repeat: _repeat,
      notes: _notes.text.trim(),
    );
    final cubit = context.read<CollectionCubit<Meeting>>();
    widget.meeting == null ? cubit.add(meeting) : cubit.update(meeting);
    context
      ..pop<void>()
      ..toast('${meeting.title} saved');
  }

  @override
  Widget build(BuildContext context) {
    final local = _prefs.home.timeAt(_start);
    final attendees = _attendees;
    final conflicts = conflictsWith(
      start: _start,
      duration: Duration(minutes: _duration),
      others: context.watch<CollectionCubit<Meeting>>().items.where(
        (m) => m.id != widget.meeting?.id,
      ),
      cityOf: catalogCity,
    );
    final isPast = _start.isBefore(DateTime.now().toUtc());
    final cities = {
      for (final a in attendees) a.city.id: a.city,
      _anchorId: catalogCity(_anchorId),
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.meeting == null ? 'Find a time' : 'Edit meeting'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Meeting title'),
            ),
            const SizedBox(height: 14),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: PickerField(
                    label: 'Date',
                    value: Fmt.weekday(local),
                    onTap: _pickDay,
                    icon: Icons.calendar_today_rounded,
                  ),
                ),
                Expanded(
                  child: PickerField(
                    label: 'People',
                    value: _invitees.isEmpty
                        ? 'Just you'
                        : 'You and ${_invitees.length}',
                    onTap: _editInvitees,
                    icon: Icons.group_add_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ChoiceChips<int>(
              values: _durations,
              selected: _duration,
              labelOf: (minutes) => '$minutes min',
              onSelected: (minutes) => setState(() => _duration = minutes),
            ),
            const SectionHeader('Best times'),
            SlotSuggestions(
              slots: _rank(local).take(8).toList(),
              home: _prefs.home,
              selected: _start,
              clock: _prefs.clock,
              onSelected: (start) => setState(() => _start = start),
            ),
            SectionHeader('${_prefs.clock(local)} for you'),
            Slider(
              value: (local.hour * 60 + local.minute).toDouble(),
              max: 1425,
              divisions: 95,
              semanticFormatterCallback: (v) => _prefs.minuteOfDay(v.round()),
              onChanged: (value) => _setLocal(local, value.round()),
            ),
            if (isPast || conflicts.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  isPast
                      ? 'This time has already passed.'
                      : 'Overlaps ${conflicts.map((m) => m.title).join(', ')}.',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.error,
                  ),
                ),
              ),
            AttendeeStrips(
              people: attendees,
              home: _prefs.home,
              start: _start,
              duration: Duration(minutes: _duration),
              clock: _prefs.clock,
            ),
            const SectionHeader('Repeat'),
            ChoiceChips<MeetingRepeat>(
              values: MeetingRepeat.values,
              selected: _repeat,
              labelOf: (repeat) => repeat.label,
              onSelected: (repeat) => setState(() => _repeat = repeat),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _anchorId,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Follows the clock in',
                helperText: 'Keeps this local time when clocks change',
              ),
              items: [
                for (final city in cities.values)
                  DropdownMenuItem(value: city.id, child: Text(city.name)),
              ],
              onChanged: (id) => setState(() => _anchorId = id!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: isPast ? null : _save,
          child: const Text('Save meeting'),
        ),
      ),
    );
  }
}

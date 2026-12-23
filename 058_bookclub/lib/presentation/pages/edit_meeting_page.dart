import 'package:flutter/services.dart';
import 'package:bookclub/core/core.dart';

import '../../domain/club.dart';
import '../../domain/meeting.dart';
import '../room_scope.dart';

/// Schedules a meeting or changes an existing one.
class EditMeetingPage extends StatefulWidget {
  const EditMeetingPage({super.key, this.clubId, this.editing});

  final String? clubId;
  final Meeting? editing;

  @override
  State<EditMeetingPage> createState() => _EditMeetingPageState();
}

class _EditMeetingPageState extends State<EditMeetingPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.editing?.title);
  late final _place = TextEditingController(text: widget.editing?.place);
  late final _agenda = TextEditingController(
    text: widget.editing?.agenda.join('\n'),
  );
  late final _readTo = TextEditingController(
    text: widget.editing?.readTo?.toString(),
  );
  late final List<Club> _clubs = context.readRoom().myClubs;
  late Club _club = _clubs.firstWhere(
    (c) => c.id == (widget.editing?.clubId ?? widget.clubId),
    orElse: () => _clubs.first,
  );
  late DateTime _start = widget.editing?.startsAt ?? _defaultStart();
  late int _minutes = widget.editing?.minutes ?? 90;

  static DateTime _defaultStart() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 7, 19);
  }

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _agenda.dispose();
    _readTo.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateTime.now().dateOnly;
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: today,
      lastDate: DateTime(today.year + 1, today.month, today.day),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _start = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _start.hour,
        _start.minute,
      ),
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _start = DateTime(
        _start.year,
        _start.month,
        _start.day,
        picked.hour,
        picked.minute,
      ),
    );
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    if (!_start.isAfter(DateTime.now())) {
      return context.toast('Choose a time in the future');
    }
    final cubit = context.read<CollectionCubit<Meeting>>();
    final agenda = [
      for (final line in _agenda.text.split('\n'))
        if (line.trim().isNotEmpty) line.trim(),
    ];
    final readTo = int.tryParse(_readTo.text);
    final current = widget.editing;
    if (current != null) {
      cubit.update(
        current.copyWith(
          title: _title.text.trim(),
          place: _place.text.trim(),
          startsAt: _start,
          minutes: _minutes,
          agenda: agenda,
          readTo: () => readTo,
        ),
      );
    } else {
      cubit.add(
        Meeting(
          id: newId(),
          clubId: _club.id,
          title: _title.text.trim(),
          place: _place.text.trim(),
          startsAt: _start,
          minutes: _minutes,
          agenda: agenda,
          readTo: readTo,
          createdById: context.meId,
          going: true,
        ),
      );
    }
    context
      ..pop<void>()
      ..toast(current == null ? 'Meeting scheduled' : 'Meeting updated');
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editing != null;
    final pages = context.readRoom().book(_club.bookId)?.pages ?? 9999;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit meeting' : 'Schedule meeting'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (!isEditing) ...[
              ChoiceChips<Club>(
                values: _clubs,
                selected: _club,
                labelOf: (c) => c.name,
                onSelected: (c) => setState(() => _club = c),
              ),
              const SizedBox(height: Gap.lg),
            ],
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: Validators.required,
            ),
            const SizedBox(height: Gap.md),
            TextFormField(
              controller: _place,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Place or call'),
              validator: Validators.required,
            ),
            const SizedBox(height: Gap.md),
            Row(
              spacing: Gap.sm,
              children: [
                Expanded(
                  flex: 3,
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.event_rounded, size: 20),
                    label: Text(Fmt.weekday(_start)),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.schedule_rounded, size: 20),
                    label: Text(Fmt.time(_start)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.lg),
            ChoiceChips<int>(
              values: const [60, 90, 120, 180],
              selected: _minutes,
              labelOf: (m) => '$m min',
              onSelected: (m) => setState(() => _minutes = m),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _readTo,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Read up to page (optional)',
              ),
              validator: (v) => (v ?? '').isEmpty
                  ? null
                  : Validators.number(min: 1, max: pages)(v),
            ),
            const SizedBox(height: Gap.md),
            TextFormField(
              controller: _agenda,
              minLines: 3,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Questions, one per line (optional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: Gap.xl),
            FilledButton(
              onPressed: _save,
              child: Text(isEditing ? 'Save changes' : 'Schedule meeting'),
            ),
          ],
        ),
      ),
    );
  }
}

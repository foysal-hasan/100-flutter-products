import 'package:staffly/core/core.dart';

import '../../domain/employee.dart';
import '../../domain/time_entry.dart';
import '../cubits/people_desk.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';

/// Adds or corrects a time entry.
class TimeFormPage extends StatefulWidget {
  const TimeFormPage({super.key, this.entry});

  final TimeEntry? entry;

  @override
  State<TimeFormPage> createState() => _TimeFormPageState();
}

class _TimeFormPageState extends State<TimeFormPage> {
  final _form = GlobalKey<FormState>();
  late final _old = widget.entry;
  late final _note = TextEditingController(text: _old?.note);
  late DateTime _day;
  late TimeOfDay _start;
  late TimeOfDay _end;
  late int _break;
  late bool _remote;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final preferences = context.read<PreferencesCubit>().state;
    _day = (_old?.start ?? _firstGap(now)).dateOnly;
    _start = _old == null
        ? const TimeOfDay(hour: 9, minute: 0)
        : TimeOfDay.fromDateTime(_old.start);
    _end = _old?.end == null
        ? const TimeOfDay(hour: 17, minute: 30)
        : TimeOfDay.fromDateTime(_old!.end!);
    _break = _old == null || _old.isRunning
        ? preferences.usualBreak
        : _old.breakMinutes;
    _remote = _old?.remote ?? preferences.startRemote;
  }

  /// The latest working day of the past two weeks without an entry.
  DateTime _firstGap(DateTime now) {
    final recorded = {
      for (final e in context.read<CollectionCubit<TimeEntry>>().items)
        if (e.employeeId == currentEmployeeId) e.start.dateOnly,
    };
    for (var back = 1; back <= 14; back++) {
      final day = DateTime(now.year, now.month, now.day - back);
      if (day.weekday <= DateTime.friday && !recorded.contains(day)) return day;
    }
    return DateTime(now.year, now.month, now.day - 1);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  DateTime _at(TimeOfDay time) =>
      DateTime(_day.year, _day.month, _day.day, time.hour, time.minute);

  TimeEntry get _entry => TimeEntry(
    id: _old?.id ?? newId(),
    employeeId: _old?.employeeId ?? currentEmployeeId,
    start: _at(_start),
    end: _at(_end),
    breakMinutes: _break,
    remote: _remote,
    note: _note.text.trim(),
  );

  Future<void> _pick(TimeOfDay initial, ValueChanged<TimeOfDay> save) async {
    final time = await showTimePicker(context: context, initialTime: initial);
    if (time != null && mounted) setState(() => save(time));
  }

  void _delete() {
    final entry = _old!;
    final cubit = context.read<CollectionCubit<TimeEntry>>()..remove(entry.id);
    PeopleDesk.of(context).log('Time', 'Deleted a time entry');
    context
      ..undoToast('Entry deleted', () => cubit.add(entry))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final entry = _entry;
    final locked = isLocked(_day, now) && !context.access.canManage;
    final problem = locked
        ? 'This week is closed. Ask your manager.'
        : timeProblem(entry, context.timeEntries, now);
    return FormScaffold(
      title: _old == null ? 'Add time' : 'Edit time',
      formKey: _form,
      submitLabel: problem == null
          ? 'Save ${formatHours(entry.worked(now))}'
          : 'Save',
      onSubmit: problem != null
          ? null
          : () {
              PeopleDesk.of(context).saveTime(_entry);
              context.pop<void>();
            },
      actions: [
        if (_old != null)
          IconButton(
            tooltip: 'Delete entry',
            onPressed: locked ? null : _delete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
      ],
      children: [
        DateField(
          label: 'Day',
          value: _day,
          onChanged: (d) => setState(() => _day = d.dateOnly),
        ),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: TapField(
                label: 'From',
                value: Fmt.time(entry.start),
                icon: Icons.schedule_rounded,
                onTap: () => _pick(_start, (t) => _start = t),
              ),
            ),
            Expanded(
              child: TapField(
                label: 'To',
                value: Fmt.time(entry.end!),
                icon: Icons.schedule_rounded,
                onTap: () => _pick(_end, (t) => _end = t),
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text('Break', style: context.text.titleSmall),
            WrapChips<int>(
              values: {0, 15, 30, 45, 60, 90, _break}.toList()..sort(),
              selected: _break,
              labelOf: (m) => m == 0 ? 'None' : '$m min',
              onSelected: (m) => setState(() => _break = m),
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Worked remotely'),
          value: _remote,
          onChanged: (v) => setState(() => _remote = v),
        ),
        TextFormField(
          controller: _note,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Note (optional)'),
        ),
        if (problem != null)
          Callout(
            problem,
            icon: Icons.error_outline_rounded,
            color: context.colors.error,
          ),
      ],
    );
  }
}

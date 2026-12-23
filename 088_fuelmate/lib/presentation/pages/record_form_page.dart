import 'package:fuelmate/core/core.dart';

import '../../domain/odometer.dart';
import '../../domain/service.dart';
import '../../domain/vehicle.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/vehicle_view.dart';
import '../widgets/form_fields.dart';

/// Logs a service visit, or edits [record] when given. Completing a reminder
/// restarts its interval.
class RecordFormPage extends StatefulWidget {
  const RecordFormPage({
    super.key,
    required this.vehicleId,
    this.task,
    this.record,
  });

  final String vehicleId;

  /// Preselected reminder.
  final ServiceTask? task;
  final ServiceRecord? record;

  @override
  State<RecordFormPage> createState() => _RecordFormPageState();
}

class _RecordFormPageState extends State<RecordFormPage> {
  final _form = GlobalKey<FormState>();
  late final Prefs _prefs = context.read<PrefsCubit>().state;
  late String? _taskId = widget.record?.taskId ?? widget.task?.id;
  late final _title = TextEditingController(
    text: widget.record?.title ?? widget.task?.title,
  );
  late final _workshop = TextEditingController(text: widget.record?.workshop);
  late final _notes = TextEditingController(text: widget.record?.notes);
  late final _cost = TextEditingController(
    text: widget.record == null ? '' : fieldNumber(widget.record!.cents / 100),
  );
  late final _odometer = TextEditingController(
    text: widget.record == null
        ? ''
        : fieldNumber(
            _prefs.units.distanceFromKm(widget.record!.odometer),
            decimals: 0,
          ),
  );
  late DateTime _date = widget.record?.date ?? DateTime.now();

  @override
  void dispose() {
    for (final c in [_title, _workshop, _notes, _cost, _odometer]) {
      c.dispose();
    }
    super.dispose();
  }

  void _pickTask(String? id) {
    final task = id == null
        ? null
        : context.read<CollectionCubit<ServiceTask>>().byId(id);
    setState(() {
      _taskId = id;
      if (task != null) _title.text = task.title;
    });
  }

  String? _odometerError(double shown, List<Reading> readings) {
    final conflict = conflictingReading(
      readings: readings,
      date: _date,
      odometer: _prefs.units.distanceToKm(shown).round(),
      ignoreId: widget.record?.id,
    );
    return conflict == null
        ? null
        : 'You logged ${_prefs.units.distance(conflict.odometer)} on '
              '${Fmt.dayMonth(conflict.date)}';
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final record = ServiceRecord(
      id: widget.record?.id ?? newId(),
      vehicleId: widget.vehicleId,
      taskId: _taskId,
      title: _title.text.trim(),
      date: _date,
      odometer: _prefs.units.distanceToKm(double.parse(_odometer.text)).round(),
      cents: (double.parse(_cost.text) * 100).round(),
      workshop: _workshop.text.trim(),
      notes: _notes.text.trim(),
    );
    final records = context.read<CollectionCubit<ServiceRecord>>();
    widget.record == null ? records.add(record) : records.update(record);

    final tasks = context.read<CollectionCubit<ServiceTask>>();
    final task = _taskId == null ? null : tasks.byId(_taskId!);
    // An older visit must not turn back a reminder that was reset since.
    if (task != null && record.odometer >= task.lastOdometer) {
      tasks.update(task.doneAt(record.odometer, record.date));
    }
    context
      ..pop<void>()
      ..toast(task == null ? 'Visit saved' : 'Saved, reminder restarted');
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = context.read<CollectionCubit<Vehicle>>().byId(
      widget.vehicleId,
    )!;
    final view = context.watchView(vehicle);
    final units = _prefs.units;
    return FormScaffold(
      title: widget.record == null ? 'New service visit' : 'Edit visit',
      formKey: _form,
      onSave: _save,
      children: [
        DropdownButtonFormField<String?>(
          initialValue: view.tasks.any((t) => t.id == _taskId) ? _taskId : null,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Completes reminder',
            helperText: 'Its interval starts again from this visit',
          ),
          items: [
            const DropdownMenuItem(child: Text('None, one-off work')),
            for (final task in view.tasks)
              DropdownMenuItem(value: task.id, child: Text(task.title)),
          ],
          onChanged: _pickTask,
        ),
        TextFormField(
          controller: _title,
          validator: Validators.required,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Work done'),
        ),
        DateField(
          label: 'Date',
          value: _date,
          onChanged: (date) => setState(() => _date = date),
        ),
        NumberField(
          controller: _odometer,
          label: 'Odometer',
          unit: units.distanceUnit,
          helper: 'Last known: ${units.distance(view.odometer)}',
          isWhole: true,
          min: 1,
          validator: (value) => _odometerError(value, view.readings),
        ),
        NumberField(
          controller: _cost,
          label: 'Cost',
          unit: _prefs.symbol,
          max: 1000000,
        ),
        TextFormField(
          controller: _workshop,
          validator: Validators.required,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Workshop',
            hintText: 'Or "Done at home"',
          ),
        ),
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
    );
  }
}

import 'package:fuelmate/core/core.dart';

import '../../domain/service.dart';
import '../../domain/vehicle.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/vehicle_view.dart';
import '../widgets/common.dart';
import '../widgets/form_fields.dart';

/// Creates a reminder, or edits [task] when given.
class TaskFormPage extends StatefulWidget {
  const TaskFormPage({super.key, required this.vehicleId, this.task});

  final String vehicleId;
  final ServiceTask? task;

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  /// Common jobs with typical intervals in km and months.
  static const _ideas = [
    ('Engine oil and filter', 10000, 12),
    ('Tyre rotation', 8000, null),
    ('Brake fluid', null, 24),
    ('Air filter', 20000, 24),
    ('Battery check', null, 12),
    ('Timing belt', 100000, 72),
  ];

  final _form = GlobalKey<FormState>();
  late final Prefs _prefs = context.read<PrefsCubit>().state;
  late final _title = TextEditingController(text: widget.task?.title);
  late final _distance = TextEditingController(
    text: _shown(widget.task?.intervalKm),
  );
  late final _months = TextEditingController(
    text: fieldNumber(widget.task?.intervalMonths, decimals: 0),
  );
  late final _lastOdometer = TextEditingController(
    text: _shown(widget.task?.lastOdometer ?? _view.odometer),
  );
  late DateTime _lastDate = widget.task?.lastDate ?? DateTime.now();

  VehicleView get _view => context.watchView(
    context.read<CollectionCubit<Vehicle>>().byId(widget.vehicleId)!,
  );

  String _shown(int? km) => fieldNumber(
    km == null ? null : _prefs.units.distanceFromKm(km),
    decimals: 0,
  );

  @override
  void dispose() {
    for (final c in [_title, _distance, _months, _lastOdometer]) {
      c.dispose();
    }
    super.dispose();
  }

  void _apply(String title, int? km, int? months) => setState(() {
    _title.text = title;
    _distance.text = _shown(km);
    _months.text = fieldNumber(months, decimals: 0);
  });

  int? _km(TextEditingController field) => field.text.trim().isEmpty
      ? null
      : _prefs.units.distanceToKm(double.parse(field.text)).round();

  void _save() {
    if (!_form.currentState!.validate()) return;
    final km = _km(_distance);
    final months = int.tryParse(_months.text);
    if (km == null && months == null) {
      context.toast('Set a distance, a number of months, or both');
      return;
    }
    final task = ServiceTask(
      id: widget.task?.id ?? newId(),
      vehicleId: widget.vehicleId,
      title: _title.text.trim(),
      intervalKm: km,
      intervalMonths: months,
      lastOdometer: _km(_lastOdometer)!,
      lastDate: _lastDate,
    );
    final cubit = context.read<CollectionCubit<ServiceTask>>();
    widget.task == null ? cubit.add(task) : cubit.update(task);
    context
      ..pop<void>()
      ..toast('Reminder saved');
  }

  @override
  Widget build(BuildContext context) {
    final unit = _prefs.units.distanceUnit;
    return FormScaffold(
      title: widget.task == null ? 'New reminder' : 'Edit reminder',
      formKey: _form,
      onSave: _save,
      deleteLabel: 'Delete reminder',
      onDelete: widget.task == null
          ? null
          : () => context
              ..removeWithUndo<ServiceTask>(widget.task!, 'Reminder deleted')
              ..pop<void>(),
      children: [
        if (widget.task == null)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (title, km, months) in _ideas)
                ActionChip(
                  label: Text(title),
                  onPressed: () => _apply(title, km, months),
                ),
            ],
          ),
        TextFormField(
          controller: _title,
          validator: Validators.required,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'What to do'),
        ),
        const SectionHeader('Repeat every', padding: EdgeInsets.only(top: 8)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(
              child: NumberField(
                controller: _distance,
                label: 'Distance',
                unit: unit,
                isWhole: true,
                isOptional: true,
                min: 100,
              ),
            ),
            Expanded(
              child: NumberField(
                controller: _months,
                label: 'Time',
                unit: 'months',
                isWhole: true,
                isOptional: true,
                min: 1,
                max: 240,
              ),
            ),
          ],
        ),
        Text(
          'With both set, whichever comes first counts.',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SectionHeader('Last done', padding: EdgeInsets.only(top: 8)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(
              child: DateField(
                label: 'On',
                value: _lastDate,
                onChanged: (date) => setState(() => _lastDate = date),
              ),
            ),
            Expanded(
              child: NumberField(
                controller: _lastOdometer,
                label: 'At',
                unit: unit,
                isWhole: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

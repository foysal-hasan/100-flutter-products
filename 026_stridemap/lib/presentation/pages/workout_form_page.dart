import 'package:stridemap/core/core.dart';

import '../../domain/run.dart';
import '../../domain/workout.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/fields.dart';

class WorkoutFormPage extends StatefulWidget {
  const WorkoutFormPage({super.key, required this.date, this.workout});

  final DateTime date;

  /// Edited workout, or null to add one.
  final Workout? workout;

  @override
  State<WorkoutFormPage> createState() => _WorkoutFormPageState();
}

class _WorkoutFormPageState extends State<WorkoutFormPage> {
  final _form = GlobalKey<FormState>();
  late final _unit = context.read<PrefsCubit>().state.unit;
  late RunType _type = widget.workout?.type ?? RunType.easy;
  late DateTime _date = widget.date.dateOnly;
  late final _distance = TextEditingController(
    text: _unit.fromKm(widget.workout?.distanceKm ?? 5).toStringAsFixed(1),
  );
  late final _pace = TextEditingController(
    text: widget.workout?.targetPace == null
        ? ''
        : _unit.paceValue(widget.workout!.targetPace!.toDouble()),
  );
  late final _note = TextEditingController(text: widget.workout?.note);

  @override
  void dispose() {
    _distance.dispose();
    _pace.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final pace = parseDuration(_pace.text);
    final workout = Workout(
      id: widget.workout?.id ?? newId(),
      date: _date,
      type: _type,
      distanceKm: _unit.toKm(double.parse(_distance.text)),
      targetPace: pace == null ? null : (pace * _unit.perKm).round(),
      note: _note.text.trim(),
      skipped: widget.workout?.skipped ?? false,
    );
    final cubit = context.read<CollectionCubit<Workout>>();
    context.pop<void>();
    await (widget.workout == null ? cubit.add(workout) : cubit.update(workout));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.workout == null ? 'Plan a workout' : 'Edit workout'),
    ),
    bottomNavigationBar: BottomAction(
      label: widget.workout == null ? 'Add to plan' : 'Save changes',
      onPressed: _save,
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          const FieldLabel('Type'),
          RunTypePicker(
            value: _type,
            onChanged: (type) => setState(() => _type = type),
          ),
          const FieldLabel('When and how far'),
          DateTimeField(
            label: 'Day',
            value: _date,
            withTime: false,
            firstDate: DateTime(DateTime.now().year - 1),
            onChanged: (date) => setState(() => _date = date),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _distance,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: Validators.number(min: 0.5, max: 200),
                  decoration: InputDecoration(
                    labelText: 'Distance',
                    suffixText: _unit.label,
                  ),
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: _pace,
                  validator: (v) =>
                      v == null || v.isEmpty || parseDuration(v) != null
                      ? null
                      : 'Use mm:ss',
                  decoration: InputDecoration(
                    labelText: 'Target pace',
                    hintText: 'By feel',
                    suffixText: '/${_unit.label}',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _note,
            minLines: 3,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Session notes',
              hintText: 'Warm-up, intervals, rest...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'A run on this day covering at least 80% of the distance completes the workout.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}

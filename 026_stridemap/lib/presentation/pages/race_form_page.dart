import 'package:stridemap/core/core.dart';

import '../../domain/race.dart';
import '../../domain/run.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/fields.dart';

class RaceFormPage extends StatefulWidget {
  const RaceFormPage({super.key, this.race});

  final Race? race;

  @override
  State<RaceFormPage> createState() => _RaceFormPageState();
}

class _RaceFormPageState extends State<RaceFormPage> {
  static const _presets = [
    ('5K', 5.0),
    ('10K', 10.0),
    ('Half', 21.1),
    ('Marathon', 42.2),
  ];

  final _form = GlobalKey<FormState>();
  late final _unit = context.read<PrefsCubit>().state.unit;
  late final _name = TextEditingController(text: widget.race?.name);
  late final _location = TextEditingController(text: widget.race?.location);
  late final _distance = TextEditingController(
    text: _unit.fromKm(widget.race?.distanceKm ?? 10).toStringAsFixed(1),
  );
  late final _target = TextEditingController(
    text: widget.race == null
        ? ''
        : Fmt.clock(Duration(seconds: widget.race!.targetSeconds)),
  );
  late DateTime _date =
      widget.race?.date ?? DateTime.now().add(const Duration(days: 56));

  @override
  void dispose() {
    for (final c in [_name, _location, _distance, _target]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final race = Race(
      id: widget.race?.id ?? newId(),
      name: _name.text.trim(),
      location: _location.text.trim(),
      date: _date,
      distanceKm: _unit.toKm(double.parse(_distance.text)),
      targetSeconds: parseDuration(_target.text)!,
      resultRunId: widget.race?.resultRunId,
    );
    final cubit = context.read<CollectionCubit<Race>>();
    context.pop<void>();
    await (widget.race == null ? cubit.add(race) : cubit.update(race));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.race == null ? 'Add race' : 'Edit race')),
    bottomNavigationBar: BottomAction(label: 'Save race', onPressed: _save),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Race name'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _location,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Location'),
          ),
          const SizedBox(height: 14),
          DateTimeField(
            label: 'Start',
            value: _date,
            onChanged: (date) => setState(() => _date = date),
          ),
          const FieldLabel('Distance and target'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, km) in _presets)
                ActionChip(
                  label: Text(label),
                  onPressed: () =>
                      _distance.text = _unit.fromKm(km).toStringAsFixed(1),
                ),
            ],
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
                  validator: Validators.number(min: 0.5, max: 300),
                  decoration: InputDecoration(
                    labelText: 'Distance',
                    suffixText: _unit.label,
                  ),
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: _target,
                  validator: (v) => parseDuration(v ?? '') == null
                      ? 'Use mm:ss or h:mm:ss'
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Target time',
                    hintText: '50:00',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

import 'package:pulsefit/core/core.dart';

import '../../domain/body.dart';
import '../../domain/units.dart';
import '../cubits/prefs_cubit.dart';

/// Adds or edits a weigh-in. There is one per day; a second replaces it.
class BodyEntrySheet extends StatefulWidget {
  const BodyEntrySheet({super.key, this.entry});

  final BodyEntry? entry;

  @override
  State<BodyEntrySheet> createState() => _BodyEntrySheetState();
}

class _BodyEntrySheetState extends State<BodyEntrySheet> {
  final _form = GlobalKey<FormState>();
  late final WeightUnit _unit = context.read<PrefsCubit>().state.unit;
  late final _weight = TextEditingController(
    text: widget.entry == null ? '' : _unit.number(widget.entry!.weight),
  );
  late final _fat = TextEditingController(
    text: widget.entry?.bodyFat?.toStringAsFixed(1),
  );
  late final _waist = TextEditingController(
    text: widget.entry?.waist?.toStringAsFixed(1),
  );
  late DateTime _date = widget.entry?.date ?? DateTime.now();

  @override
  void dispose() {
    _weight.dispose();
    _fat.dispose();
    _waist.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (date != null && mounted) setState(() => _date = date);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<BodyEntry>>();
    final existing =
        widget.entry ??
        cubit.items.where((e) => e.date.isSameDay(_date)).firstOrNull;
    final entry = BodyEntry(
      id: existing?.id ?? newId(),
      date: _date,
      weight: _unit.toKg(double.parse(_weight.text.replaceAll(',', ''))),
      bodyFat: double.tryParse(_fat.text),
      waist: double.tryParse(_waist.text),
    );
    existing == null ? cubit.add(entry) : cubit.update(entry);
    context.pop<void>();
  }

  static String? Function(String?) _optional(num min, num max) =>
      (value) => value == null || value.trim().isEmpty
      ? null
      : Validators.number(min: min, max: max)(value);

  @override
  Widget build(BuildContext context) {
    const decimal = TextInputType.numberWithOptions(decimal: true);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.entry == null ? 'Weigh in' : 'Edit weigh-in',
                  style: context.text.titleLarge,
                ),
              ),
              TextButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.event_rounded, size: 18),
                label: Text(
                  _date.isSameDay(DateTime.now())
                      ? 'Today'
                      : Fmt.dayMonth(_date),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          TextFormField(
            controller: _weight,
            keyboardType: decimal,
            validator: Validators.number(
              min: _unit.fromKg(25).round(),
              max: _unit.fromKg(300).round(),
            ),
            decoration: InputDecoration(
              labelText: 'Weight',
              suffixText: _unit.label,
            ),
          ),
          const SizedBox(height: Gap.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Gap.md,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _fat,
                  keyboardType: decimal,
                  validator: _optional(2, 60),
                  decoration: const InputDecoration(
                    labelText: 'Body fat',
                    suffixText: '%',
                  ),
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: _waist,
                  keyboardType: decimal,
                  validator: _optional(40, 200),
                  decoration: const InputDecoration(
                    labelText: 'Waist',
                    suffixText: 'cm',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}

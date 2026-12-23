import 'package:medimate/core/core.dart';

import '../../domain/care.dart';
import '../../domain/medication.dart';
import '../../domain/schedule_draft.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/fields.dart';
import '../widgets/med_context.dart';
import '../widgets/pill_art.dart';
import '../widgets/schedule_editor.dart';

class MedicationFormPage extends StatefulWidget {
  const MedicationFormPage({super.key, this.medication});

  final Medication? medication;

  @override
  State<MedicationFormPage> createState() => _MedicationFormPageState();
}

class _MedicationFormPageState extends State<MedicationFormPage> {
  static const _colors = [
    0xFFF8FAFC,
    0xFFF5B83D,
    0xFFF97066,
    0xFFF4A3B5,
    0xFF8B5CF6,
    0xFF3B82F6,
    0xFF22B8A6,
    0xFF9A4B3C,
  ];

  final _form = GlobalKey<FormState>();
  late final Medication? _old = widget.medication;
  late final _name = TextEditingController(text: _old?.name);
  late final _strength = TextEditingController(text: _old?.strength);
  late final _quantity = TextEditingController(
    text: formatAmount(_old?.quantity ?? 1),
  );
  late final _stock = TextEditingController(
    text: formatAmount(_old?.stock ?? 30),
  );
  late final _notes = TextEditingController(text: _old?.notes);
  late MedForm _kind = _old?.form ?? MedForm.tablet;
  late int _color = _old?.color ?? _colors[1];
  late MealTiming _meal = _old?.meal ?? MealTiming.any;
  late String? _contactId = _old?.contactId;
  late String _personId =
      _old?.personId ?? context.read<PrefsCubit>().state.personId;
  late ScheduleDraft _schedule = _old == null
      ? ScheduleDraft(startDate: DateTime.now().dateOnly)
      : ScheduleDraft.of(_old);

  @override
  void dispose() {
    for (final c in [_name, _strength, _quantity, _stock, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final problem = _schedule.problem;
    if (problem != null) return context.toast(problem);
    final med = Medication(
      id: _old?.id ?? newId(),
      personId: _personId,
      name: _name.text.trim(),
      strength: _strength.text.trim(),
      form: _kind,
      color: _color,
      repeat: _schedule.repeat,
      weekdays: _schedule.weekdays,
      intervalDays: _schedule.intervalDays,
      times: _schedule.repeat == Repeat.asNeeded ? const [] : _schedule.times,
      quantity: double.parse(_quantity.text),
      stock: double.parse(_stock.text),
      startDate: _schedule.startDate,
      endDate: _schedule.endDate,
      pausedFrom: _old?.pausedFrom,
      meal: _meal,
      contactId: _contactId,
      notes: _notes.text.trim(),
      minHoursBetween: _schedule.minHoursBetween,
      maxPerDay: _schedule.maxPerDay,
    );
    final cubit = context.read<CollectionCubit<Medication>>();
    context.pop<void>();
    await (_old == null ? cubit.add(med) : cubit.update(med));
  }

  @override
  Widget build(BuildContext context) {
    final doctors = context.contacts
        .where((c) => c.kind == ContactKind.doctor)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(_old == null ? 'New medication' : 'Edit medication'),
      ),
      bottomNavigationBar: BottomAction(
        label: 'Save medication',
        onPressed: _save,
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PillArt(form: _kind, color: _color, size: 112),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    spacing: 12,
                    children: [
                      TextFormField(
                        controller: _name,
                        validator: Validators.required,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(labelText: 'Name'),
                      ),
                      TextFormField(
                        controller: _strength,
                        validator: Validators.required,
                        decoration: const InputDecoration(
                          labelText: 'Strength',
                          hintText: '10 mg',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const FieldLabel('How it looks'),
            ChoiceChips<MedForm>(
              values: MedForm.values,
              selected: _kind,
              labelOf: (f) => f.label,
              onSelected: (f) => setState(() => _kind = f),
            ),
            const SizedBox(height: 14),
            _ColorRow(
              colors: _colors,
              selected: _color,
              onSelected: (c) => setState(() => _color = c),
            ),
            if (context.people.length > 1) ...[
              const FieldLabel('Who takes it'),
              ChoiceChips<String>(
                values: [for (final p in context.people) p.id],
                selected: _personId,
                labelOf: context.personName,
                onSelected: (id) => setState(() => _personId = id),
              ),
            ],
            const FieldLabel('Schedule'),
            ScheduleEditor(
              draft: _schedule,
              onChanged: (draft) => setState(() => _schedule = draft),
            ),
            const FieldLabel('Amount and stock'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                for (final (label, controller, min) in [
                  ('Per dose', _quantity, 0.1),
                  ('In stock', _stock, 0.0),
                ])
                  Expanded(
                    child: TextFormField(
                      controller: controller,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: Validators.number(min: min, max: 9999),
                      decoration: InputDecoration(
                        labelText: label,
                        suffixText: _kind.unit,
                      ),
                    ),
                  ),
              ],
            ),
            const FieldLabel('Food'),
            ChoiceChips<MealTiming>(
              values: MealTiming.values,
              selected: _meal,
              labelOf: (m) => m.label,
              onSelected: (m) => setState(() => _meal = m),
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<String?>(
              initialValue: doctors.any((d) => d.id == _contactId)
                  ? _contactId
                  : null,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Prescribed by'),
              items: [
                const DropdownMenuItem(child: Text('Nobody')),
                for (final doctor in doctors)
                  DropdownMenuItem(value: doctor.id, child: Text(doctor.name)),
              ],
              onChanged: (id) => setState(() => _contactId = id),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notes,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes',
                hintText: 'Storage, appearance, instructions on the label',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorRow extends StatelessWidget {
  const _ColorRow({
    required this.colors,
    required this.selected,
    required this.onSelected,
  });

  final List<int> colors;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      for (final (i, color) in colors.indexed)
        Semantics(
          button: true,
          selected: color == selected,
          label: 'Colour ${i + 1}',
          child: InkResponse(
            onTap: () => onSelected(color),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color(color),
                border: Border.all(
                  color: color == selected
                      ? context.colors.primary
                      : context.colors.outlineVariant,
                  width: color == selected ? 3 : 1,
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

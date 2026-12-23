import 'package:petpals/core/core.dart';

import '../../domain/care.dart';

/// Files something that happened: a visit, a treatment or a purchase.
Future<void> showRecordSheet(
  BuildContext context, {
  required String petId,
  CareRecord? editing,
}) async {
  final cubit = context.read<CollectionCubit<CareRecord>>();
  final record = await context.sheet<CareRecord>(
    (_) => _RecordForm(petId: petId, editing: editing),
  );
  if (record == null) return;
  await (editing == null ? cubit.add(record) : cubit.update(record));
}

class _RecordForm extends StatefulWidget {
  const _RecordForm({required this.petId, required this.editing});

  final String petId;
  final CareRecord? editing;

  @override
  State<_RecordForm> createState() => _RecordFormState();
}

class _RecordFormState extends State<_RecordForm> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.editing?.title);
  late final _cost = TextEditingController(
    text: (widget.editing?.cost ?? 0) == 0
        ? null
        : widget.editing!.cost.toStringAsFixed(2),
  );
  late final _note = TextEditingController(text: widget.editing?.note);
  late CareType _type = widget.editing?.type ?? CareType.checkup;
  late DateTime _date = widget.editing?.date ?? DateTime.now();

  @override
  void dispose() {
    _title.dispose();
    _cost.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 20),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cost = double.tryParse(_cost.text.replaceAll(',', '')) ?? 0;
    context.pop(
      CareRecord(
        id: widget.editing?.id ?? newId(),
        petId: widget.petId,
        type: _type,
        title: _title.text.trim(),
        date: _date,
        cost: (cost * 100).round() / 100,
        validUntil: _type == CareType.vaccine
            ? DateTime(_date.year + 1, _date.month, _date.day)
            : null,
        note: _note.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.editing == null ? 'New record' : 'Edit record',
          style: context.text.headlineSmall,
        ),
        const SizedBox(height: Gap.lg),
        ChoiceChips<CareType>(
          values: CareType.values,
          selected: _type,
          labelOf: (t) => t.label,
          onSelected: (t) => setState(() => _type = t),
        ),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _title,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'What happened?'),
          validator: Validators.required,
        ),
        const SizedBox(height: Gap.md),
        Row(
          spacing: Gap.sm,
          children: [
            Expanded(
              child: TextFormField(
                controller: _cost,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Cost',
                  prefixText: r'$ ',
                ),
                validator: (v) => (v ?? '').trim().isEmpty
                    ? null
                    : Validators.number(min: 0, max: 99999)(v),
              ),
            ),
            Expanded(
              child: OutlinedButton(
                onPressed: _pickDate,
                child: Text(Fmt.date(_date)),
              ),
            ),
          ],
        ),
        const SizedBox(height: Gap.md),
        TextFormField(
          controller: _note,
          minLines: 2,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Note (optional)'),
        ),
        if (_type == CareType.vaccine)
          Padding(
            padding: const EdgeInsets.only(top: Gap.sm),
            child: Text(
              'Vaccines count as valid for one year.',
              style: context.text.bodySmall,
            ),
          ),
        const SizedBox(height: Gap.xl),
        FilledButton(onPressed: _save, child: const Text('Save record')),
      ],
    ),
  );
}

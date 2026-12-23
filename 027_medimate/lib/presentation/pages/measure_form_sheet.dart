import 'package:medimate/core/core.dart';

import '../../domain/care.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/fields.dart';

/// Adds or edits one reading.
class MeasureFormSheet extends StatefulWidget {
  const MeasureFormSheet({super.key, required this.kind, this.reading});

  final MeasureKind kind;
  final Measurement? reading;

  @override
  State<MeasureFormSheet> createState() => _MeasureFormSheetState();
}

class _MeasureFormSheetState extends State<MeasureFormSheet> {
  final _form = GlobalKey<FormState>();
  late final _value = TextEditingController(text: _text(widget.reading?.value));
  late final _second = TextEditingController(
    text: _text(widget.reading?.secondValue),
  );
  late final _note = TextEditingController(text: widget.reading?.note);
  late DateTime _at = widget.reading?.at ?? DateTime.now();

  String _text(double? value) =>
      value?.toStringAsFixed(widget.kind.decimals) ?? '';

  @override
  void dispose() {
    _value.dispose();
    _second.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final reading = Measurement(
      id: widget.reading?.id ?? newId(),
      personId:
          widget.reading?.personId ?? context.read<PrefsCubit>().state.personId,
      kind: widget.kind,
      value: double.parse(_value.text),
      secondValue: widget.kind.hasTwoValues ? double.parse(_second.text) : null,
      at: _at,
      note: _note.text.trim(),
    );
    final cubit = context.read<CollectionCubit<Measurement>>();
    context.pop<void>();
    await (widget.reading == null ? cubit.add(reading) : cubit.update(reading));
  }

  String? _lower(String? value) {
    final error = Validators.number(min: widget.kind.min, max: widget.kind.max)(
      value,
    );
    if (error != null) return error;
    final upper = double.tryParse(_value.text);
    return upper != null && double.parse(value!) >= upper
        ? 'Below the first value'
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final kind = widget.kind;
    const keyboard = TextInputType.numberWithOptions(decimal: true);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.reading == null ? kind.label : 'Edit reading',
            style: context.text.headlineSmall,
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _value,
                  autofocus: widget.reading == null,
                  keyboardType: keyboard,
                  validator: Validators.number(min: kind.min, max: kind.max),
                  decoration: InputDecoration(
                    labelText: kind.hasTwoValues ? 'Systolic' : 'Value',
                    suffixText: kind.unit,
                  ),
                ),
              ),
              if (kind.hasTwoValues)
                Expanded(
                  child: TextFormField(
                    controller: _second,
                    keyboardType: keyboard,
                    validator: _lower,
                    decoration: InputDecoration(
                      labelText: 'Diastolic',
                      suffixText: kind.unit,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          DateTimeField(
            label: 'Measured',
            value: _at,
            lastDate: DateTime.now(),
            onChanged: (at) => setState(() => _at = at),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Note (optional)'),
          ),
          const SizedBox(height: 18),
          FilledButton(onPressed: _save, child: const Text('Save reading')),
        ],
      ),
    );
  }
}

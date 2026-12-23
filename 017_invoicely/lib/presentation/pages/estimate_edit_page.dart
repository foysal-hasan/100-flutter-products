import 'package:invoicely/core/core.dart';

import '../../domain/estimate.dart';
import '../../domain/invoice.dart';
import '../books.dart';
import '../cubits/business_cubit.dart';
import '../widgets/kit.dart';
import '../widgets/line_editor.dart';

class EstimateEditPage extends StatefulWidget {
  const EstimateEditPage({super.key, this.existing, this.clientId});

  final Estimate? existing;
  final String? clientId;

  @override
  State<EstimateEditPage> createState() => _EstimateEditPageState();
}

class _EstimateEditPageState extends State<EstimateEditPage> {
  late String? _clientId = widget.existing?.clientId ?? widget.clientId;
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _totals = TotalsDraft(
    totals: widget.existing?.totals,
    taxPercent: context.read<BusinessCubit>().state.taxPercent,
  );
  late final _note = TextEditingController(text: widget.existing?.note);
  late DateTime _validUntil =
      widget.existing?.validUntil ??
      DateTime.now().dateOnly.add(const Duration(days: 21));

  @override
  void dispose() {
    _title.dispose();
    _totals.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final existing = widget.existing;
    final cubit = context.store<Estimate>();
    final value = Estimate(
      id: existing?.id ?? newId(),
      number: existing?.number ?? nextNumber(cubit.items.map((e) => e.number)),
      clientId: _clientId!,
      title: _title.text.trim(),
      totals: _totals.value,
      issued: existing?.issued ?? DateTime.now(),
      validUntil: _validUntil,
      answer: existing?.answer ?? EstimateStatus.draft,
      note: _note.text.trim(),
    );
    existing == null ? cubit.add(value) : cubit.update(value);
    context
      ..pop<void>()
      ..toast('Estimate saved');
  }

  @override
  Widget build(BuildContext context) => FormPage(
    title: widget.existing == null ? 'New estimate' : 'Edit estimate',
    submitLabel: 'Save estimate',
    header: DraftTotal(_totals.value),
    onSubmit: _save,
    children: [
      ClientPicker(
        value: _clientId,
        onChanged: (v) => setState(() => _clientId = v),
      ),
      TextFormField(
        controller: _title,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Project title'),
        validator: Validators.required,
      ),
      DateField(
        label: 'Price valid until',
        value: _validUntil,
        first: DateTime.now().dateOnly,
        onChanged: (d) => setState(() => _validUntil = d),
      ),
      LineItemsEditor(draft: _totals, onChanged: () => setState(() {})),
      TextFormField(
        controller: _note,
        minLines: 1,
        maxLines: 3,
        decoration: const InputDecoration(
          labelText: 'Scope or conditions (optional)',
        ),
      ),
    ],
  );
}

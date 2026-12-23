import 'package:budgetbee/core/core.dart';

import '../../domain/bill.dart';
import '../../domain/envelope.dart';
import '../budget_context.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/kit.dart';

class BillEditPage extends StatefulWidget {
  const BillEditPage({super.key, this.existing});

  final Bill? existing;

  @override
  State<BillEditPage> createState() => _BillEditPageState();
}

class _BillEditPageState extends State<BillEditPage> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _amount = TextEditingController(
    text: widget.existing?.amount.toStringAsFixed(2),
  );
  late String? _envelopeId = widget.existing?.envelopeId;
  late Cadence _cadence = widget.existing?.cadence ?? Cadence.monthly;
  late DateTime _due = widget.existing?.nextDue ?? DateTime.now();

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  Bill _draft() {
    final existing = widget.existing;
    return Bill(
      id: existing?.id ?? newId(),
      name: _name.text.trim(),
      envelopeId: _envelopeId ?? '',
      amount: MoneyField.parse(_amount.text),
      cadence: _cadence,
      nextDue: _due.dateOnly,
      anchorDay: existing != null && existing.nextDue.isSameDay(_due)
          ? existing.anchorDay
          : _due.day,
      paused: existing?.paused ?? false,
    );
  }

  void _save() {
    final cubit = context.store<Bill>();
    widget.existing == null ? cubit.add(_draft()) : cubit.update(_draft());
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final envelopes = context
        .watchBook()
        .envelopes
        .where((e) => !e.archived || e.id == _envelopeId)
        .toList();
    final draft = _draft();
    final second = draft.dueAfter(draft.nextDue);
    return FormPage(
      title: widget.existing == null ? 'New bill' : 'Edit bill',
      submitLabel: 'Save bill',
      onSubmit: _save,
      children: [
        TextFormField(
          key: const ValueKey('bill_name'),
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Who do you pay?'),
          validator: Validators.required,
        ),
        MoneyField(
          controller: _amount,
          fieldKey: const ValueKey('bill_amount'),
          label: 'Amount',
          symbol: context.watch<PrefsCubit>().state.symbol,
          onChanged: (_) => setState(() {}),
        ),
        DropdownButtonFormField<String>(
          initialValue: envelopes.any((e) => e.id == _envelopeId)
              ? _envelopeId
              : null,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Pay from envelope'),
          validator: Validators.required,
          items: [
            for (final Envelope(:id, :name) in envelopes)
              DropdownMenuItem(value: id, child: Text(name)),
          ],
          onChanged: (v) => setState(() => _envelopeId = v),
        ),
        DropdownButtonFormField<Cadence>(
          initialValue: _cadence,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Repeats'),
          items: [
            for (final c in Cadence.values)
              DropdownMenuItem(value: c, child: Text(c.label)),
          ],
          onChanged: (v) => setState(() => _cadence = v ?? _cadence),
        ),
        DateField(
          label: 'Next due',
          value: _due,
          onChanged: (d) => setState(() => _due = d),
        ),
        Notice(
          'Then ${Fmt.date(second)} and ${Fmt.date(draft.dueAfter(second))}. '
          'Costs about ${context.money(draft.monthlyCost)} a month.',
          icon: Icons.event_repeat_rounded,
        ),
      ],
    );
  }
}

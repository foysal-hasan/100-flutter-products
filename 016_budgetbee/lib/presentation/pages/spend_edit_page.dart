import 'package:budgetbee/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/money.dart';
import '../../domain/spend.dart';
import '../budget_context.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/kit.dart';
import '../widgets/split_editor.dart';

/// Creates, edits or duplicates an expense.
class SpendEditPage extends StatefulWidget {
  const SpendEditPage({
    super.key,
    this.existing,
    this.template,
    this.envelopeId,
  });

  final Spend? existing;

  /// Copied into a new expense dated today.
  final Spend? template;
  final String? envelopeId;

  @override
  State<SpendEditPage> createState() => _SpendEditPageState();
}

class _SpendEditPageState extends State<SpendEditPage> {
  late final Spend? _source = widget.existing ?? widget.template;
  late final _amount = TextEditingController(
    text: _source?.amount.toStringAsFixed(2),
  );
  late final _payee = TextEditingController(text: _source?.payee);
  late final _memo = TextEditingController(text: _source?.memo);
  late DateTime _date = widget.existing?.date ?? DateTime.now();
  late List<SplitDraft> _splits = [
    for (final s in _source?.splits ?? const <SpendPart>[])
      SplitDraft(s.envelopeId, s.amount),
    if (_source == null) SplitDraft(widget.envelopeId),
  ];
  String? _splitError;

  @override
  void dispose() {
    _amount.dispose();
    _payee.dispose();
    _memo.dispose();
    for (final split in _splits) {
      split.dispose();
    }
    super.dispose();
  }

  double get _total => MoneyField.parse(_amount.text);

  List<SpendPart> get _parts => _splits.length == 1
      ? [SpendPart(_splits.single.envelopeId ?? '', _total)]
      : [for (final s in _splits) SpendPart(s.envelopeId ?? '', s.amount)];

  void _usePayee(String name) {
    final last = payeeStats(
      context.store<Spend>().items,
    ).where((p) => p.name == name).firstOrNull?.spends.first;
    setState(() {
      _payee.text = name;
      if (last != null && _splits.length == 1) {
        _splits.single.envelopeId = last.splits.first.envelopeId;
      }
    });
  }

  void _setSplits(List<SplitDraft> next) => setState(() {
    for (final draft in _splits) {
      if (!next.contains(draft)) draft.dispose();
    }
    _splits = next;
    _splitError = null;
  });

  void _save() {
    final error = validateSplits(_parts, _total);
    if (error != null) {
      setState(() => _splitError = error);
      return;
    }
    final existing = widget.existing;
    final value = Spend(
      id: existing?.id ?? newId(),
      payee: _payee.text.trim(),
      date: _date,
      splits: _parts,
      memo: _memo.text.trim(),
      cleared: existing?.cleared ?? false,
      billId: existing?.billId,
    );
    final cubit = context.store<Spend>();
    existing == null ? cubit.add(value) : cubit.update(value);
    context
      ..pop<void>()
      ..toast(existing == null ? 'Expense logged' : 'Expense updated');
  }

  @override
  Widget build(BuildContext context) {
    final budget = context.watchBook().month(_date);
    final symbol = context.watch<PrefsCubit>().state.symbol;
    final payees = payeeStats(context.watchAll<Spend>());
    final open = widget.existing?.splits.map((s) => s.envelopeId) ?? const [];
    final choices = [
      for (final s in budget.statuses)
        if (!s.envelope.archived || open.contains(s.envelope.id)) s,
    ];
    final single = _splits.length == 1 ? _splits.single.envelopeId : null;
    final status = single == null ? null : budget.of(single);
    final after = status == null
        ? 0.0
        : roundCents(
            status.available +
                (monthOf(widget.existing?.date ?? DateTime(0)) == monthOf(_date)
                    ? widget.existing!.amountFrom(single!)
                    : 0) -
                _total,
          );
    return FormPage(
      title: widget.existing == null ? 'Log spending' : 'Edit expense',
      submitLabel: 'Save expense',
      onSubmit: _save,
      children: [
        TextFormField(
          key: const ValueKey('spend_amount'),
          controller: _amount,
          autofocus: _source == null,
          onChanged: (_) => setState(() => _splitError = null),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: context.text.displaySmall,
          validator: Validators.number(min: 0.01, max: 1000000),
          decoration: InputDecoration(
            labelText: 'Amount',
            hintText: '0.00',
            hintStyle: context.text.displaySmall?.copyWith(
              color: context.colors.outlineVariant,
            ),
            prefixText: '$symbol ',
          ),
        ),
        TextFormField(
          key: const ValueKey('spend_payee'),
          controller: _payee,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Paid to'),
          validator: Validators.required,
        ),
        if (_source == null && payees.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                for (final p in payees.take(6))
                  ActionChip(
                    label: Text(p.name),
                    onPressed: () => _usePayee(p.name),
                  ),
              ],
            ),
          ),
        SplitEditor(
          drafts: _splits,
          choices: choices,
          total: _total,
          error: _splitError,
          onChanged: _setSplits,
          onEdited: () => setState(() => _splitError = null),
        ),
        if (status != null && _total > 0)
          Notice(
            after < 0
                ? 'This overspends ${status.envelope.name} by ${context.money(-after)}'
                : '${context.money(after)} stays in ${status.envelope.name}',
            icon: after < 0
                ? Icons.warning_amber_rounded
                : Icons.check_circle_outline_rounded,
            color: after < 0 ? context.colors.error : null,
          ),
        DateField(
          label: 'Date',
          value: _date,
          last: DateTime.now(),
          onChanged: (d) => setState(() => _date = d),
        ),
        TextFormField(
          controller: _memo,
          maxLines: 2,
          minLines: 1,
          decoration: const InputDecoration(labelText: 'Note (optional)'),
        ),
      ],
    );
  }
}

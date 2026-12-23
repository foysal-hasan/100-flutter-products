import 'package:loanlens/core/core.dart';

import '../../domain/debt.dart';
import '../../domain/loan.dart';
import '../lens.dart';
import '../widgets/kit.dart';

class DebtEditPage extends StatefulWidget {
  const DebtEditPage({super.key, this.existing, this.template});

  final Debt? existing;

  /// A saved offer the user has signed.
  final Loan? template;

  @override
  State<DebtEditPage> createState() => _DebtEditPageState();
}

class _DebtEditPageState extends State<DebtEditPage> {
  late final Loan? _template = widget.template;
  late final _name = TextEditingController(
    text: widget.existing?.name ?? _template?.name,
  );
  late final _lender = TextEditingController(text: widget.existing?.lender);
  late final _balance = TextEditingController(
    text: (widget.existing?.openingBalance ?? _template?.principal)
        ?.toStringAsFixed(2),
  );
  late final _original = TextEditingController(
    text: widget.existing?.original?.toStringAsFixed(2),
  );
  late final _rate = TextEditingController(
    text: (widget.existing?.annualRate ?? _template?.annualRate)?.toString(),
  );
  late final _payment = TextEditingController(
    text: (widget.existing?.payment ?? _template?.emi)?.toStringAsFixed(2),
  );
  late DebtKind _kind = widget.existing?.kind ?? DebtKind.personal;
  late DateTime _firstDue =
      widget.existing?.firstDue ??
      DateTime.now().dateOnly.add(const Duration(days: 30));

  @override
  void dispose() {
    for (final field in [
      _name,
      _lender,
      _balance,
      _original,
      _rate,
      _payment,
    ]) {
      field.dispose();
    }
    super.dispose();
  }

  Debt get _draft => Debt(
    id: widget.existing?.id ?? newId(),
    name: _name.text.trim(),
    lender: _lender.text.trim(),
    kind: _kind,
    openingBalance: MoneyField.parse(_balance.text),
    annualRate: MoneyField.parse(_rate.text),
    payment: MoneyField.parse(_payment.text),
    firstDue: _firstDue.dateOnly,
    original: _original.text.trim().isEmpty
        ? null
        : MoneyField.parse(_original.text),
    rateChanges: widget.existing?.rateChanges ?? const [],
  );

  void _save() {
    final cubit = context.store<Debt>();
    final debt = _draft;
    widget.existing == null ? cubit.add(debt) : cubit.update(debt);
    context
      ..pop<void>()
      ..toast('${debt.name} saved');
  }

  @override
  Widget build(BuildContext context) {
    final symbol = context.prefs.symbol;
    final draft = _draft;
    final months = DebtView(draft, const [], DateTime.now()).monthsLeft;
    final ready = draft.openingBalance > 0 && draft.payment > 0;
    return FormPage(
      title: widget.existing == null ? 'Add a loan' : 'Edit loan',
      submitLabel: 'Save loan',
      onSubmit: _save,
      header: !ready
          ? null
          : Text(
              months == null
                  ? 'This instalment does not cover the interest'
                  : 'Paid off in ${formatTerm(months)}',
              style: context.text.titleSmall?.copyWith(
                color: months == null ? context.colors.error : null,
              ),
            ),
      children: [
        TextFormField(
          key: const ValueKey('debt_name'),
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'What is it for?'),
          validator: Validators.required,
        ),
        TextFormField(
          key: const ValueKey('debt_lender'),
          controller: _lender,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Lender'),
          validator: Validators.required,
        ),
        ChoiceChips<DebtKind>(
          values: DebtKind.values,
          selected: _kind,
          labelOf: (k) => k.label,
          onSelected: (k) => setState(() => _kind = k),
        ),
        MoneyField(
          controller: _balance,
          fieldKey: const ValueKey('debt_balance'),
          label: 'Owed when tracking starts',
          symbol: symbol,
          onChanged: (_) => setState(() {}),
        ),
        MoneyField(
          controller: _original,
          label: 'Borrowed at first (optional)',
          symbol: symbol,
          optional: true,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Expanded(
              flex: 2,
              child: TextFormField(
                key: const ValueKey('debt_rate'),
                controller: _rate,
                onChanged: (_) => setState(() {}),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Rate',
                  suffixText: '%',
                ),
                validator: Validators.number(min: 0, max: 60),
              ),
            ),
            Expanded(
              flex: 3,
              child: MoneyField(
                controller: _payment,
                fieldKey: const ValueKey('debt_payment'),
                label: 'Instalment',
                symbol: symbol,
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        DateField(
          label: 'First instalment to track',
          value: _firstDue,
          onChanged: (d) => setState(() => _firstDue = d),
        ),
        const Notice('The same day repeats every month'),
      ],
    );
  }
}

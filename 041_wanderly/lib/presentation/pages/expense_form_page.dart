import 'package:wanderly/core/core.dart';

import '../../domain/currency.dart';
import '../../domain/expense.dart';
import '../../domain/trip.dart';
import '../travel_context.dart';
import '../widgets/form_fields.dart';
import '../widgets/kinds.dart';

/// Logs an expense for a trip, optionally prefilled, or edits [expense].
class ExpenseFormPage extends StatefulWidget {
  const ExpenseFormPage({
    super.key,
    required this.tripId,
    this.expense,
    this.title,
    this.category,
    this.amount,
  });

  final String tripId;
  final Expense? expense;
  final String? title;
  final ActivityKind? category;
  final double? amount;

  @override
  State<ExpenseFormPage> createState() => _ExpenseFormPageState();
}

class _ExpenseFormPageState extends State<ExpenseFormPage> {
  final _form = GlobalKey<FormState>();
  late final Trip _trip = context.read<TripCubit>().byId(widget.tripId)!;
  late final _title = TextEditingController(
    text: widget.expense?.title ?? widget.title,
  );
  late final _amount = TextEditingController(text: _initialAmount);
  late final _rate = TextEditingController(
    text: '${widget.expense?.rate ?? 1}',
  );
  late String _currency = widget.expense?.currency ?? _trip.currency;
  late ActivityKind _category =
      widget.expense?.category ?? widget.category ?? ActivityKind.food;
  late DateTime _date = widget.expense?.date ?? DateTime.now();
  late String _paidBy = widget.expense?.paidBy ?? Trip.me;
  late final Set<String> _sharedBy = {
    ...widget.expense?.sharedBy ?? _trip.travellerIds,
  };

  String get _initialAmount {
    final expense = widget.expense;
    if (expense != null) return (expense.cents / 100).toStringAsFixed(2);
    final amount = widget.amount ?? 0;
    return amount > 0 ? amount.toStringAsFixed(2) : '';
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _rate.dispose();
    super.dispose();
  }

  Expense get _draft => Expense(
    id: widget.expense?.id ?? newId(),
    tripId: _trip.id,
    title: _title.text.trim(),
    category: _category,
    cents: ((double.tryParse(_amount.text.replaceAll(',', '')) ?? 0) * 100)
        .round(),
    currency: _currency,
    rate: double.tryParse(_rate.text) ?? 1,
    date: _date,
    paidBy: _paidBy,
    sharedBy: [
      for (final id in _trip.travellerIds)
        if (_sharedBy.contains(id)) id,
    ],
  );

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_date.year - 2),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _sharedBy.isEmpty) return;
    final cubit = context.read<ExpenseCubit>();
    final saved = widget.expense == null
        ? await cubit.add(_draft)
        : await cubit.update(_draft);
    if (!mounted || !saved) return;
    context
      ..toast('Expense saved')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final draft = _draft;
    final isForeign = _currency != _trip.currency;
    final share = draft.shares.values.firstOrNull ?? 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.expense == null ? 'Add expense' : 'Edit expense'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    key: const ValueKey('expenseAmount'),
                    controller: _amount,
                    onChanged: (_) => setState(() {}),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: Validators.number(min: 0.01, max: 1000000000),
                    decoration: const InputDecoration(labelText: 'Amount'),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: CurrencyField(
                    value: _currency,
                    onChanged: (code) => setState(() {
                      _currency = code;
                      _rate.text = Currencies.rate(
                        code,
                        _trip.currency,
                      ).toStringAsPrecision(4);
                    }),
                  ),
                ),
              ],
            ),
            if (isForeign) ...[
              const SizedBox(height: 14),
              TextFormField(
                controller: _rate,
                onChanged: (_) => setState(() {}),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: Validators.number(min: 0.000001),
                decoration: InputDecoration(
                  labelText: '1 $_currency in ${_trip.currency}',
                  helperText:
                      'Comes to ${cents(draft.tripCents, _trip.currency)}. '
                      'Adjust to your card rate.',
                ),
              ),
            ],
            const SizedBox(height: 14),
            TextFormField(
              key: const ValueKey('expenseTitle'),
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'What was it for?'),
            ),
            const SizedBox(height: 14),
            ChoiceChips<ActivityKind>(
              values: ActivityKind.values,
              selected: _category,
              labelOf: (k) => k.label,
              onSelected: (k) => setState(() => _category = k),
            ),
            const SizedBox(height: 14),
            PickerField(
              icon: Icons.event_outlined,
              label: 'Date',
              value: Fmt.pattern('EEE, d MMM y', _date),
              onTap: _pickDate,
            ),
            if (_trip.companions.isNotEmpty) ...[
              const SectionHeader('Paid by'),
              ChoiceChips<String>(
                values: _trip.travellerIds,
                selected: _paidBy,
                labelOf: (id) => travellerName(_trip, id),
                onSelected: (id) => setState(() => _paidBy = id),
              ),
              const SectionHeader('Shared by'),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final id in _trip.travellerIds)
                      CheckboxListTile(
                        value: _sharedBy.contains(id),
                        title: Text(travellerName(_trip, id)),
                        onChanged: (on) => setState(
                          () => on ?? false
                              ? _sharedBy.add(id)
                              : _sharedBy.remove(id),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _sharedBy.isEmpty
                    ? 'Pick at least one person.'
                    : '${cents(share, _trip.currency)} each',
                style: context.text.titleSmall?.copyWith(
                  color: _sharedBy.isEmpty
                      ? context.colors.error
                      : context.colors.primary,
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _sharedBy.isEmpty ? null : _save,
              child: const Text('Save expense'),
            ),
          ],
        ),
      ),
    );
  }
}

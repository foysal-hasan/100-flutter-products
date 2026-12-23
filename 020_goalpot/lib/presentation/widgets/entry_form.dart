import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../../domain/money.dart';
import '../cubits/prefs_cubit.dart';
import '../pots.dart';
import 'kit.dart';

/// Deposit into or withdrawal from one pot.
class EntryForm extends StatefulWidget {
  const EntryForm({super.key, required this.progress, required this.isDeposit});

  final GoalProgress progress;
  final bool isDeposit;

  @override
  State<EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<EntryForm> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String _by = '';
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final amount = MoneyField.parse(value ?? '');
    final p = widget.progress;
    final error =
        Validators.number()(value) ??
        p.validateAmount(amount, isDeposit: widget.isDeposit);
    if (error != null) return error;
    // Read, not watched: this runs from the submit callback.
    final cap = context.read<PrefsCubit>().state.capAtTarget;
    return widget.isDeposit && cap && amount > p.remaining
        ? 'Only ${p.remaining.toStringAsFixed(2)} is missing'
        : null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final amount = MoneyField.parse(_amount.text);
    final p = widget.progress;
    final fills = widget.isDeposit && amount >= p.remaining;
    final entry = Entry(
      id: newId(),
      goalId: p.goal.id,
      amount: widget.isDeposit ? amount : -amount,
      date: _date,
      note: _note.text.trim(),
      by: _by,
    );
    context
      ..pop<void>()
      ..addEntries([entry], fills ? '${p.goal.name} is full!' : 'Saved');
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.progress;
    final amount = MoneyField.parse(_amount.text);
    final after = roundCents(
      widget.isDeposit ? p.saved + amount : p.saved - amount,
    );
    final suggestions = widget.isDeposit
        ? {
            if (p.neededPerMonth < p.remaining) p.neededPerMonth,
            for (final v in const [20.0, 50.0, 100.0])
              if (v < p.remaining) v,
            p.remaining,
          }
        : {p.saved};
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text(
            widget.isDeposit
                ? 'Add to ${p.goal.name}'
                : 'Take from ${p.goal.name}',
            style: context.text.headlineSmall,
          ),
          TextFormField(
            key: const ValueKey('entry_amount'),
            controller: _amount,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: _validate,
            decoration: InputDecoration(
              labelText: 'Amount',
              prefixText: '${context.prefs.symbol} ',
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                for (final value in suggestions.where((v) => v > 0))
                  ActionChip(
                    label: Text(
                      value == p.remaining || !widget.isDeposit
                          ? 'All ${context.money(value)}'
                          : context.money(value),
                    ),
                    onPressed: () =>
                        setState(() => _amount.text = value.toStringAsFixed(2)),
                  ),
              ],
            ),
          ),
          if (widget.isDeposit && p.goal.members.isNotEmpty)
            ChoiceChips<String>(
              values: ['', ...p.goal.members],
              selected: _by,
              labelOf: (m) => m.isEmpty ? 'From me' : 'From $m',
              onSelected: (m) => setState(() => _by = m),
            ),
          DateField(
            label: 'Date',
            value: _date,
            last: DateTime.now(),
            onChanged: (d) => setState(() => _date = d),
          ),
          TextFormField(
            controller: _note,
            decoration: InputDecoration(
              labelText: widget.isDeposit
                  ? 'Note (optional)'
                  : 'What for? (optional)',
            ),
          ),
          if (amount > 0 && after >= 0)
            Notice(
              '${context.money(after)} in the pot, ${Fmt.percent(p.goal.target <= 0 ? 0 : (after / p.goal.target).clamp(0, 1))} full',
              icon: Icons.savings_outlined,
            ),
          FilledButton(
            onPressed: _save,
            child: Text(
              widget.isDeposit ? 'Confirm deposit' : 'Confirm withdrawal',
            ),
          ),
        ],
      ),
    );
  }
}

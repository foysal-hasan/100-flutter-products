import 'package:budgetbee/core/core.dart';

import '../../domain/budget.dart';
import '../../domain/envelope.dart';
import '../../domain/money.dart';
import '../budget_context.dart';
import '../cubits/prefs_cubit.dart';
import 'kit.dart';

/// Moves this month's money between two envelopes.
class MoveForm extends StatefulWidget {
  const MoveForm({super.key, this.fromId, this.toId, this.amount});

  final String? fromId;
  final String? toId;
  final double? amount;

  @override
  State<MoveForm> createState() => _MoveFormState();
}

class _MoveFormState extends State<MoveForm> {
  final _form = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.amount?.toStringAsFixed(2),
  );
  late String? _from =
      widget.fromId ??
      (widget.toId == null
          ? null
          : suggestDonor(
              context.readBook().month(DateTime.now()),
              widget.toId!,
            )?.envelope.id);
  late String? _to = widget.toId;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _move(EnvelopeStatus? from) {
    if (!_form.currentState!.validate() || from == null) return;
    context.store<Move>().add(
      Move(
        id: newId(),
        fromId: _from!,
        toId: _to!,
        amount: MoneyField.parse(_amount.text),
        date: DateTime.now(),
      ),
    );
    context
      ..pop<void>()
      ..toast('Money moved');
  }

  @override
  Widget build(BuildContext context) {
    final budget = context.watchBook().month(DateTime.now());
    final symbol = context.watch<PrefsCubit>().state.symbol;
    final from = _from == null ? null : budget.of(_from!);
    final to = _to == null ? null : budget.of(_to!);
    final amount = MoneyField.parse(_amount.text);
    String line(EnvelopeStatus status, double change) =>
        '${status.envelope.name}: ${context.money(status.available)} to '
        '${context.money(roundCents(status.available + change))}';
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text('Move money', style: context.text.headlineSmall),
          DropdownButtonFormField<String>(
            initialValue: _from,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'From'),
            validator: Validators.required,
            items: [
              for (final s in budget.active.where(
                (s) => s.available > 0 || s.envelope.id == _from,
              ))
                DropdownMenuItem(
                  value: s.envelope.id,
                  child: Text(
                    '${s.envelope.name} (${context.money(s.available)})',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (v) => setState(() => _from = v),
          ),
          DropdownButtonFormField<String>(
            initialValue: _to,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Into'),
            validator: (v) => v == null
                ? 'Required'
                : v == _from
                ? 'Choose a different envelope'
                : null,
            items: [
              for (final s in budget.active)
                DropdownMenuItem(
                  value: s.envelope.id,
                  child: Text(s.envelope.name),
                ),
            ],
            onChanged: (v) => setState(() => _to = v),
          ),
          TextFormField(
            key: const ValueKey('move_amount'),
            controller: _amount,
            onChanged: (_) => setState(() {}),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Amount',
              prefixText: '$symbol ',
            ),
            validator: (v) =>
                Validators.number()(v) ??
                (from == null
                    ? null
                    : validateMove(from, '', MoneyField.parse(v ?? ''))),
          ),
          if (from != null && to != null && amount > 0)
            Notice(
              '${line(from, -amount)}\n${line(to, amount)}',
              icon: Icons.swap_horiz_rounded,
            ),
          FilledButton(
            onPressed: () => _move(from),
            child: const Text('Move money'),
          ),
        ],
      ),
    );
  }
}

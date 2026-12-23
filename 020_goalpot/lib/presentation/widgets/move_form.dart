import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../pots.dart';
import 'kit.dart';

/// Moves money from one pot to another as two linked entries.
class MoveForm extends StatefulWidget {
  const MoveForm({super.key, required this.from});

  final GoalProgress from;

  @override
  State<MoveForm> createState() => _MoveFormState();
}

class _MoveFormState extends State<MoveForm> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  String? _toId;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _move(GoalProgress? to) {
    if (!_form.currentState!.validate() || to == null) return;
    final amount = MoneyField.parse(_amount.text);
    final moveId = newId();
    final now = DateTime.now();
    Entry half(Goal goal, double amount, String note) => Entry(
      id: newId(),
      goalId: goal.id,
      amount: amount,
      date: now,
      source: EntrySource.move,
      note: note,
      moveId: moveId,
    );
    context
      ..pop<void>()
      ..addEntries([
        half(widget.from.goal, -amount, 'To ${to.goal.name}'),
        half(to.goal, amount, 'From ${widget.from.goal.name}'),
      ], 'Moved to ${to.goal.name}');
  }

  @override
  Widget build(BuildContext context) {
    final from = widget.from;
    final others = context
        .watchPots()
        .where((p) => p.goal.isActive && p.goal.id != from.goal.id)
        .toList();
    final to = others.where((p) => p.goal.id == _toId).firstOrNull;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text('Move money', style: context.text.headlineSmall),
          Text('${context.money(from.saved)} is in ${from.goal.name}'),
          DropdownButtonFormField<String>(
            initialValue: _toId,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Into'),
            validator: Validators.required,
            items: [
              for (final p in others)
                DropdownMenuItem(
                  value: p.goal.id,
                  child: Text(
                    p.isComplete
                        ? '${p.goal.name}, full'
                        : '${p.goal.name}, ${context.money(p.remaining, decimals: 0)} missing',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (v) => setState(() => _toId = v),
          ),
          TextFormField(
            key: const ValueKey('move_amount'),
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Amount',
              prefixText: '${context.prefs.symbol} ',
            ),
            validator: (v) =>
                Validators.number()(v) ??
                from.validateAmount(
                  MoneyField.parse(v ?? ''),
                  isDeposit: false,
                ),
          ),
          FilledButton(
            onPressed: () => _move(to),
            child: const Text('Move money'),
          ),
        ],
      ),
    );
  }
}

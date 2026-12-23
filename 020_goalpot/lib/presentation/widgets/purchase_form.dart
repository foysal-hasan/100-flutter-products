import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../../domain/money.dart';
import '../../domain/rule.dart';
import '../pots.dart';
import 'kit.dart';

/// Rounds a purchase up for every active round-up rule.
class PurchaseForm extends StatefulWidget {
  const PurchaseForm({super.key, required this.rules});

  final List<SaveRule> rules;

  @override
  State<PurchaseForm> createState() => _PurchaseFormState();
}

class _PurchaseFormState extends State<PurchaseForm> {
  final _form = GlobalKey<FormState>();
  final _price = TextEditingController();
  final _shop = TextEditingController();

  @override
  void dispose() {
    _price.dispose();
    _shop.dispose();
    super.dispose();
  }

  double get _change {
    final price = MoneyField.parse(_price.text);
    return sumMoney(widget.rules.map((r) => r.spareChange(price)));
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final price = MoneyField.parse(_price.text);
    final now = DateTime.now();
    final entries = [
      for (final rule in widget.rules)
        if (rule.spareChange(price) > 0)
          Entry(
            id: newId(),
            goalId: rule.goalId,
            amount: rule.spareChange(price),
            date: now,
            source: EntrySource.roundUp,
            note: _shop.text.trim(),
          ),
    ];
    context.pop();
    if (entries.isEmpty) {
      context.toast('An even amount, no change this time');
    } else {
      context.addEntries(entries, 'Kept the change');
    }
  }

  @override
  Widget build(BuildContext context) {
    final goals = context.watchAll<Goal>();
    final names = {
      for (final r in widget.rules)
        goals.where((g) => g.id == r.goalId).firstOrNull?.name,
    }.nonNulls.join(' and ');
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text('Keep the change', style: context.text.headlineSmall),
          MoneyField(
            controller: _price,
            fieldKey: const ValueKey('purchase_price'),
            label: 'What did it cost?',
            symbol: context.prefs.symbol,
            onChanged: (_) => setState(() {}),
          ),
          TextFormField(
            controller: _shop,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Where? (optional)'),
          ),
          if (_change > 0)
            Notice(
              '${context.money(_change)} goes to $names',
              icon: Icons.toll_rounded,
            ),
          FilledButton(onPressed: _save, child: const Text('Round it up')),
        ],
      ),
    );
  }
}

import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import 'kit.dart';

class CostDraft {
  CostDraft([CostItem? item])
    : name = TextEditingController(text: item?.name),
      amount = TextEditingController(text: item?.amount.toStringAsFixed(2)),
      paid = item?.paid ?? false;

  final TextEditingController name;
  final TextEditingController amount;
  final bool paid;

  CostItem get value =>
      CostItem(name.text.trim(), MoneyField.parse(amount.text), paid: paid);

  void dispose() {
    name.dispose();
    amount.dispose();
  }
}

/// Optional breakdown whose sum becomes the target.
class CostEditor extends StatelessWidget {
  const CostEditor({
    super.key,
    required this.costs,
    required this.symbol,
    required this.onChanged,
  });

  final List<CostDraft> costs;
  final String symbol;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      for (final cost in costs)
        Row(
          key: ObjectKey(cost),
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Expanded(
              flex: 6,
              child: TextFormField(
                controller: cost.name,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Item'),
                validator: Validators.required,
              ),
            ),
            Expanded(
              flex: 5,
              child: MoneyField(
                controller: cost.amount,
                label: 'Cost',
                symbol: symbol,
                onChanged: (_) => onChanged(),
              ),
            ),
            IconButton(
              tooltip: 'Remove item',
              onPressed: () {
                costs.remove(cost);
                cost.dispose();
                onChanged();
              },
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () {
            costs.add(CostDraft());
            onChanged();
          },
          icon: const Icon(Icons.playlist_add_rounded),
          label: Text(
            costs.isEmpty ? 'List what it will cost' : 'Add another item',
          ),
        ),
      ),
    ],
  );
}

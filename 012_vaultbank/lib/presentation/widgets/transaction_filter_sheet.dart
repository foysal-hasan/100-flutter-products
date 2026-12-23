import 'package:vaultbank/core/core.dart';

import '../../domain/bank.dart';
import '../../domain/transaction_filter.dart';

/// Account, card, period, amount and order. Pops the new filter.
class TransactionFilterSheet extends StatefulWidget {
  const TransactionFilterSheet({
    super.key,
    required this.initial,
    required this.bank,
  });

  final TransactionFilter initial;
  final Bank bank;

  @override
  State<TransactionFilterSheet> createState() => _TransactionFilterSheetState();
}

class _TransactionFilterSheetState extends State<TransactionFilterSheet> {
  late String? _accountId = widget.initial.accountId;
  late String? _cardId = widget.initial.cardId;
  late int? _days = widget.initial.days;
  late double? _minAmount = widget.initial.minAmount;
  late TransactionSort _sort = widget.initial.sort;

  @override
  Widget build(BuildContext context) {
    const header = EdgeInsets.only(top: 18, bottom: 8);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Filter and sort', style: context.text.titleLarge),
            ),
            TextButton(
              onPressed: () => context.pop(
                TransactionFilter(
                  query: widget.initial.query,
                  category: widget.initial.category,
                ),
              ),
              child: const Text('Reset'),
            ),
          ],
        ),
        const SectionHeader('Order', padding: header),
        ChoiceChips<TransactionSort>(
          values: TransactionSort.values,
          labelOf: (s) => s.label,
          selected: _sort,
          onSelected: (s) => setState(() => _sort = s),
        ),
        const SectionHeader('Period', padding: header),
        ChoiceChips<int?>(
          values: const [null, 7, 30, 90],
          labelOf: (d) => d == null ? 'Any time' : 'Last $d days',
          selected: _days,
          onSelected: (d) => setState(() => _days = d),
        ),
        const SectionHeader('Account', padding: header),
        ChoiceChips<String?>(
          values: [null, for (final a in widget.bank.accounts) a.id],
          labelOf: (id) => widget.bank.account(id)?.name ?? 'Any',
          selected: _accountId,
          onSelected: (id) => setState(() => _accountId = id),
        ),
        const SectionHeader('Card', padding: header),
        ChoiceChips<String?>(
          values: [null, for (final c in widget.bank.cards) c.id],
          labelOf: (id) => widget.bank.card(id)?.label ?? 'Any',
          selected: _cardId,
          onSelected: (id) => setState(() => _cardId = id),
        ),
        const SectionHeader('Amount', padding: header),
        ChoiceChips<double?>(
          values: const [null, 25, 100, 500],
          labelOf: (v) =>
              v == null ? 'Any' : 'Over ${Fmt.money(v, decimals: 0)}',
          selected: _minAmount,
          onSelected: (v) => setState(() => _minAmount = v),
        ),
        const SizedBox(height: Gap.xl),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => context.pop(
              TransactionFilter(
                query: widget.initial.query,
                category: widget.initial.category,
                accountId: _accountId,
                cardId: _cardId,
                days: _days,
                minAmount: _minAmount,
                sort: _sort,
              ),
            ),
            child: const Text('Show transactions'),
          ),
        ),
      ],
    );
  }
}

import 'package:vaultbank/core/core.dart';

import '../../domain/money.dart';
import '../bank_context.dart';
import '../widgets/transaction_tile.dart';

/// Merchants and purchases of one spending category.
class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key, required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    final items = context
        .watchBank()
        .transactions
        .where((t) => t.category == category)
        .toList();
    final totals = <String, double>{};
    for (final t in items) {
      totals[t.title] = cents((totals[t.title] ?? 0) - t.amount);
    }
    final merchants = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = sumCents(merchants.map((m) => m.value));
    return Scaffold(
      appBar: AppBar(title: Text(category)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            'Last three months',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          Text(Fmt.money(total), style: context.text.displaySmall),
          const SectionHeader('Top names'),
          for (final m in merchants.take(5))
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(m.key, style: context.text.titleSmall),
                      ),
                      Text(Fmt.money(m.value)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: total <= 0 ? 0 : (m.value / total).clamp(0.0, 1.0),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(6),
                    color: category.categoryColor,
                    backgroundColor: category.categoryColor.withValues(
                      alpha: 0.14,
                    ),
                  ),
                ],
              ),
            ),
          SectionHeader('${items.length} transactions'),
          for (final t in items) TransactionTile(t, detail: Fmt.date(t.date)),
        ],
      ),
    );
  }
}

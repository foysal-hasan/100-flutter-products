import 'package:vaultbank/core/core.dart';

import '../../domain/bank.dart';
import '../../domain/transaction.dart';
import '../bank_context.dart';
import '../widgets/transaction_tile.dart';
import 'category_page.dart';

/// Where the money goes, month by month.
class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  int _back = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Insights')),
    body: CollectionView<BankTransaction>(
      builder: (context, _) {
        final now = DateTime.now();
        final months = [
          for (var i = 2; i >= 0; i--) DateTime(now.year, now.month - i),
        ];
        return _Report(
          bank: context.watchBank(),
          months: months,
          selected: months[2 - _back],
          onSelected: (m) => setState(() => _back = 2 - months.indexOf(m)),
        );
      },
    ),
  );
}

class _Report extends StatelessWidget {
  const _Report({
    required this.bank,
    required this.months,
    required this.selected,
    required this.onSelected,
  });

  final Bank bank;
  final List<DateTime> months;
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final categories = bank.spendingByCategory(selected);
    final spent = bank.spentIn(selected);
    final received = bank.receivedIn(selected);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        ChoiceChips<DateTime>(
          values: months.reversed.toList(),
          labelOf: (m) => Fmt.pattern('MMMM', m),
          selected: selected,
          onSelected: onSelected,
        ),
        const SizedBox(height: Gap.xl),
        Center(
          child: DonutChart(
            size: 214,
            thickness: 26,
            points: [
              for (final c in categories)
                ChartPoint(c.key, c.value, color: c.key.categoryColor),
            ],
            center: SizedBox(
              width: 140,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Money out',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  FittedBox(
                    child: Text(
                      Fmt.money(spent),
                      style: context.text.headlineSmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: Gap.xl),
        Row(
          spacing: Gap.sm,
          children: [
            Expanded(
              child: StatTile(
                label: 'Money in',
                value: Fmt.money(received),
                color: const Color(0xFF1F9D61),
                icon: Icons.south_west_rounded,
              ),
            ),
            Expanded(
              child: StatTile(
                label: received >= spent ? 'Kept' : 'Overspent',
                value: Fmt.money((received - spent).abs()),
                color: received >= spent
                    ? context.colors.tertiary
                    : context.colors.error,
                icon: Icons.savings_outlined,
              ),
            ),
          ],
        ),
        const SectionHeader('By category'),
        if (categories.isEmpty) const Text('Nothing spent in this month.'),
        for (final c in categories)
          InkWell(
            onTap: () => context.push<void>(CategoryPage(category: c.key)),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  CategoryBadge(c.key, size: 40),
                  const SizedBox(width: Gap.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                c.key == 'Payment' ? 'To people' : c.key,
                                style: context.text.titleSmall,
                              ),
                            ),
                            Text(
                              Fmt.money(c.value),
                              style: context.text.titleSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: spent <= 0 ? 0 : c.value / spent,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(6),
                          color: c.key.categoryColor,
                          backgroundColor: c.key.categoryColor.withValues(
                            alpha: 0.14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SectionHeader('Three months'),
        BarChart(
          height: 160,
          highlight: months.indexOf(selected),
          format: (v) => Fmt.money(v, decimals: 0),
          points: [
            for (final m in months)
              ChartPoint(Fmt.pattern('MMM', m), bank.spentIn(m)),
          ],
        ),
      ],
    );
  }
}

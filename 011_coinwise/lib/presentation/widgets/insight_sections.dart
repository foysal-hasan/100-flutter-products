import 'package:coinwise/core/core.dart';

import '../../domain/books.dart';
import '../../domain/insights.dart';
import '../../domain/ledger.dart';
import '../books_context.dart';
import '../pages/category_page.dart';
import '../pages/merchant_page.dart';
import 'category_icon.dart';

/// Spending so far against the same days of the previous month.
class PaceCard extends StatelessWidget {
  const PaceCard({super.key, required this.comparison, required this.income});

  final PeriodComparison comparison;
  final bool income;

  @override
  Widget build(BuildContext context) {
    final prefs = context.watchPreferences();
    final delta = comparison.delta(income: income);
    final isGood = income ? delta >= 0 : delta <= 0;
    final tone = isGood ? context.colors.primary : context.colors.error;
    final verb = income ? 'earned' : 'spent';
    return AppCard(
      child: Row(
        children: [
          Icon(
            delta > 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
            color: tone,
          ),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Text(
              delta == 0
                  ? 'You $verb exactly as much as by this day last month.'
                  : 'You $verb ${prefs.money(delta.abs())} '
                        '${delta > 0 ? 'more' : 'less'} than by this day last '
                        'month.',
              style: context.text.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class MoversSection extends StatelessWidget {
  const MoversSection({
    super.key,
    required this.movers,
    required this.books,
    required this.income,
  });

  final List<CategoryChange> movers;
  final Books books;
  final bool income;

  @override
  Widget build(BuildContext context) {
    if (movers.isEmpty) return const SizedBox.shrink();
    final prefs = context.watchPreferences();
    return Column(
      children: [
        const SectionHeader('What changed'),
        for (final m in movers.take(4))
          InkWell(
            onTap: () =>
                context.push<void>(CategoryPage(categoryId: m.categoryId)),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  CategoryIcon(books.category(m.categoryId), size: 38),
                  const SizedBox(width: Gap.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          books.category(m.categoryId).name,
                          style: context.text.titleSmall,
                        ),
                        Text(
                          '${prefs.money(m.before)} to ${prefs.money(m.now)}',
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    prefs.signed(m.delta),
                    style: context.text.titleSmall?.copyWith(
                      color: (m.delta > 0) == income
                          ? context.colors.primary
                          : context.colors.error,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class WeekdaySection extends StatelessWidget {
  const WeekdaySection({super.key, required this.averages});

  final List<double> averages;

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final prefs = context.watchPreferences();
    var peak = 0;
    for (var i = 1; i < 7; i++) {
      if (averages[i] > averages[peak]) peak = i;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Average by weekday'),
        BarChart(
          height: 130,
          color: context.colors.tertiary,
          highlight: peak,
          format: (v) => prefs.money(v, whole: true),
          points: [
            for (var i = 0; i < 7; i++) ChartPoint(_days[i], averages[i]),
          ],
        ),
        const SizedBox(height: Gap.sm),
        Text(
          'Recurring bills are left out.',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class TopMerchants extends StatelessWidget {
  const TopMerchants({
    super.key,
    required this.title,
    required this.merchants,
    required this.ledger,
  });

  final String title;
  final List<MapEntry<String, double>> merchants;
  final Ledger ledger;

  @override
  Widget build(BuildContext context) {
    if (merchants.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        SectionHeader(title),
        for (final (i, m) in merchants.indexed)
          InkWell(
            onTap: () => context.push<void>(MerchantPage(merchant: m.key)),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${i + 1}',
                      style: context.text.titleMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      m.key,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                  ),
                  Text(
                    '${ledger.where((e) => e.title == m.key).entries.length}x',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: Gap.md),
                  Text(
                    context.watchPreferences().money(m.value),
                    style: context.text.titleSmall,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class MonthRow extends StatelessWidget {
  const MonthRow({
    super.key,
    required this.label,
    required this.ledger,
    required this.onTap,
  });

  final String label;
  final Ledger ledger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.sm),
    child: AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 13, 10, 13),
      child: Row(
        children: [
          Expanded(child: Text(label, style: context.text.titleSmall)),
          Text(
            context.watchPreferences().signed(ledger.net),
            style: context.text.titleSmall?.copyWith(
              color: ledger.net < 0
                  ? context.colors.error
                  : context.colors.primary,
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );
}

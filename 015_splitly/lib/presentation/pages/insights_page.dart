import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import '../../domain/group_stats.dart';
import '../../domain/money.dart';
import '../../domain/people.dart';
import '../book_context.dart';
import '../widgets/common.dart';
import '../widgets/stats_section.dart';
import 'group_page.dart';

/// The user's own share of all costs, one currency at a time.
class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  Currency? _currency;

  /// The expense reduced to what the user consumed.
  static Expense _mine(Expense e) => Expense(
    id: e.id,
    groupId: e.groupId,
    title: e.title,
    category: e.category,
    paidBy: {me: e.shares[me]!},
    shares: {me: e.shares[me]!},
    date: e.date,
    createdBy: e.createdBy,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Insights')),
    body: CollectionView<Expense>(
      builder: (context, _) {
        final book = context.watchBook();
        final currencies = [
          for (final c in Currency.values)
            if (book.groups.any((g) => g.currency == c)) c,
        ];
        final currency = _currency ?? currencies.firstOrNull ?? Currency.usd;
        final groups = {
          for (final g in book.groups)
            if (g.currency == currency) g.id: g,
        };
        final mine = [
          for (final e in book.expenses)
            if (groups.containsKey(e.groupId) && (e.shares[me] ?? 0) > 0)
              _mine(e),
        ];
        if (mine.isEmpty) {
          return const EmptyState(
            icon: Icons.insights_rounded,
            title: 'No shared costs yet',
            message: 'Your share of group expenses is summed up here.',
          );
        }
        final stats = GroupStats(mine);
        final months = stats.monthly(DateTime.now(), count: 4);
        final perGroup = [
          for (final g in groups.values)
            (
              g,
              GroupStats(mine.where((e) => e.groupId == g.id).toList()).total,
            ),
        ].where((g) => g.$2 > 0).toList()..sort((a, b) => b.$2.compareTo(a.$2));
        final paid = book.expenses
            .where((e) => groups.containsKey(e.groupId))
            .fold<int>(0, (s, e) => s + (e.paidBy[me] ?? 0));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            if (currencies.length > 1) ...[
              ChoiceChips<Currency>(
                values: currencies,
                labelOf: (c) => c.code,
                selected: currency,
                onSelected: (c) => setState(() => _currency = c),
              ),
              const SizedBox(height: Gap.lg),
            ],
            const Muted('Your share this month'),
            Text(
              currency.format(months.last.$2),
              style: context.text.displaySmall,
            ),
            const SizedBox(height: Gap.lg),
            BarChart(
              height: 170,
              highlight: months.length - 1,
              format: (v) => currency.format((v * 100).round()),
              points: [
                for (final (month, cents) in months)
                  ChartPoint(Fmt.pattern('MMM', month), cents / 100),
              ],
            ),
            const SizedBox(height: Gap.lg),
            Row(
              spacing: Gap.sm,
              children: [
                Expanded(
                  child: StatTile(
                    label: 'Your share in total',
                    value: currency.format(stats.total),
                    icon: Icons.pie_chart_outline_rounded,
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'You paid up front',
                    value: currency.format(paid),
                    icon: Icons.volunteer_activism_outlined,
                    color: context.colors.tertiary,
                  ),
                ),
              ],
            ),
            const SectionHeader('What you spend it on'),
            CategoryBreakdown(
              categories: stats.byCategory,
              format: currency.format,
            ),
            const SectionHeader('By group'),
            for (final (group, cents) in perGroup)
              InkWell(
                onTap: () => context.push<void>(GroupPage(groupId: group.id)),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(group.kind.icon, color: Color(group.color)),
                          const SizedBox(width: Gap.md),
                          Expanded(
                            child: Text(
                              group.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleSmall,
                            ),
                          ),
                          Text(
                            currency.format(cents),
                            style: context.text.titleSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: cents / stats.total,
                        minHeight: 7,
                        borderRadius: BorderRadius.circular(7),
                        color: Color(group.color),
                        backgroundColor: Color(
                          group.color,
                        ).withValues(alpha: 0.15),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

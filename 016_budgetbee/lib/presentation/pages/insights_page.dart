import 'package:budgetbee/core/core.dart';

import '../../domain/budget.dart';
import '../../domain/envelope.dart';
import '../../domain/insights.dart';
import '../budget_context.dart';
import '../cubits/month_cubit.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/envelope_visuals.dart';
import '../widgets/kit.dart';
import '../widgets/month_bar.dart';
import 'envelope_detail_page.dart';
import 'month_review_page.dart';
import 'payee_detail_page.dart';
import 'payees_page.dart';

class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Insights')),
    body: CollectionView<Envelope>(
      empty: const EmptyState(
        icon: Icons.donut_large_outlined,
        title: 'Nothing to compare yet',
        message: 'Create an envelope and log some spending first.',
      ),
      builder: (context, _) {
        final book = context.watchBook();
        final month = context.watch<MonthCubit>().state;
        final budget = book.month(month);
        final now = DateTime.now();
        final isCurrent = month.year == now.year && month.month == now.month;
        final trend = spendingTrend(book, month);
        final payees = payeeStats(
          book.spends.where(
            (s) => s.date.year == month.year && s.date.month == month.month,
          ),
        );
        final symbol = context.watch<PrefsCubit>().state.symbol;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          children: [
            MonthBar(first: book.firstMonth),
            const SizedBox(height: 8),
            if (budget.spent <= 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: EmptyState(
                  icon: Icons.donut_large_outlined,
                  title: 'No spending this month',
                ),
              )
            else ...[
              _GroupSplit(budget: budget),
              const SizedBox(height: 14),
              Notice(
                isCurrent
                    ? 'At this pace the month ends near ${context.money(projectedSpend(budget.spent, now), exact: false)}. See the review.'
                    : 'See how ${Fmt.pattern('MMMM', month)} went',
                icon: Icons.auto_graph_rounded,
                onTap: () => context.push<void>(MonthReviewPage(month: month)),
              ),
              const SectionHeader('Month by month'),
              BarChart(
                points: [
                  for (final (date, value) in trend)
                    ChartPoint(Fmt.pattern('MMM', date), value),
                ],
                color: honey,
                highlight: trend.length - 1,
                format: (v) => symbol + Fmt.compact(v.round()),
              ),
              const SectionHeader('Plan against spending'),
              for (final status in _bySpend(budget)) _PlanRow(status: status),
              SectionHeader(
                'Top payees',
                actionLabel: 'See all',
                onAction: () => context.push<void>(const PayeesPage()),
              ),
              ListCard(
                children: [for (final p in payees.take(5)) PayeeRow(payee: p)],
              ),
            ],
          ],
        );
      },
    ),
  );

  static List<EnvelopeStatus> _bySpend(MonthBudget budget) =>
      budget.statuses.where((s) => s.spent > 0).toList()
        ..sort((a, b) => b.spent.compareTo(a.spent));
}

class PayeeRow extends StatelessWidget {
  const PayeeRow({super.key, required this.payee});

  final PayeeStats payee;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Avatar(payee.name, size: 40),
    title: Text(payee.name, maxLines: 1, overflow: TextOverflow.ellipsis),
    titleTextStyle: context.text.titleSmall,
    subtitle: Text(
      payee.spends.length == 1
          ? '1 visit'
          : '${payee.spends.length} visits · ${context.money(payee.average)} on average',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    trailing: Text(context.money(payee.total), style: context.text.titleSmall),
    onTap: () => context.push<void>(PayeeDetailPage(name: payee.name)),
  );
}

const _groupColors = {
  EnvelopeGroup.essentials: ink,
  EnvelopeGroup.lifestyle: honey,
  EnvelopeGroup.savings: Color(0xFF12A594),
};

class _GroupSplit extends StatelessWidget {
  const _GroupSplit({required this.budget});

  final MonthBudget budget;

  @override
  Widget build(BuildContext context) {
    final groups = spentByGroup(budget);
    final dark = Theme.of(context).brightness == Brightness.dark;
    Color tone(EnvelopeGroup g) => dark && g == EnvelopeGroup.essentials
        ? const Color(0xFFD9CFB4)
        : _groupColors[g]!;
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        spacing: 20,
        children: [
          DonutChart(
            size: 136,
            thickness: 20,
            points: [
              for (final MapEntry(:key, :value) in groups.entries)
                ChartPoint(key.label, value, color: tone(key)),
            ],
            center: Padding(
              padding: const EdgeInsets.all(24),
              child: FittedBox(
                child: Text(
                  context.money(budget.spent, exact: false),
                  style: context.text.titleLarge,
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              spacing: 12,
              children: [
                for (final MapEntry(:key, :value) in groups.entries)
                  Row(
                    spacing: 8,
                    children: [
                      Icon(Icons.hexagon_rounded, size: 16, color: tone(key)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(key.label, style: context.text.bodySmall),
                            Text(
                              '${context.money(value, exact: false)} · ${Fmt.percent(value / budget.spent)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleSmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({required this.status});

  final EnvelopeStatus status;

  @override
  Widget build(BuildContext context) {
    final envelope = status.envelope;
    final over = status.available < 0;
    final tone = over ? context.colors.error : toneOf(context, envelope);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.push<void>(EnvelopeDetailPage(id: envelope.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Column(
          spacing: 7,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(envelope.name, style: context.text.titleSmall),
                ),
                Text(
                  '${context.money(status.spent, exact: false)} of ${context.money(status.funded, exact: false)}',
                  style: context.text.bodySmall?.copyWith(
                    color: over ? context.colors.error : null,
                  ),
                ),
              ],
            ),
            LinearProgressIndicator(
              value: status.usedRatio.clamp(0.0, 1.0),
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              color: tone,
              backgroundColor: tone.withValues(alpha: 0.14),
            ),
          ],
        ),
      ),
    );
  }
}

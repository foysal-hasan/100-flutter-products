import 'package:satoshi_view/core/core.dart';

import '../../domain/plan.dart';
import '../../domain/rebalance.dart';
import '../../domain/tax_report.dart';
import '../portfolio_context.dart';
import '../widgets/common.dart';
import '../widgets/portfolio_sections.dart';
import 'plan_form_page.dart';
import 'rebalance_page.dart';
import 'simulator_page.dart';
import 'tax_page.dart';

/// Hub for savings plans and the tools around the portfolio.
class PlanPage extends StatelessWidget {
  const PlanPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Plan'),
      actions: [
        IconButton(
          tooltip: 'New savings plan',
          onPressed: () => context.push<void>(const PlanFormPage()),
          icon: const Icon(Icons.add_rounded),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<SavingsPlan>(
      builder: (context, plans) {
        final market = context.watchMarket();
        final ledger = context.watchLedger();
        final now = DateTime.now();
        final steps = rebalance(
          values: {
            for (final p in ledger.positions)
              p.coinId: p.valueAt(market.price(p.coinId)),
          },
          targets: context.watch<CollectionCubit<Target>>().items,
        );
        final trades = steps.where((s) => s.trade != 0).length;
        final report = TaxReport(ledger, now.year);
        final monthly = plans
            .where((p) => !p.isPaused)
            .fold<double>(0, (s, p) => s + p.monthlyAmount);
        final due = plans.where((p) => p.isDue(now)).toList();
        final waiting = plans.where((p) => !p.isDue(now)).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            SectionHeader(
              'Savings plans',
              actionLabel: 'New',
              onAction: () => context.push<void>(const PlanFormPage()),
              padding: const EdgeInsets.only(top: 4, bottom: 4),
            ),
            Muted(
              plans.isEmpty
                  ? 'Buy a little on a schedule and ignore the noise.'
                  : 'About ${market.money.value(monthly)} a month',
            ),
            const SizedBox(height: Gap.md),
            for (final p in due)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: DuePlanCard(p),
              ),
            for (final p in [...due, ...waiting])
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: _PlanCard(p, market: market),
              ),
            const SectionHeader('Tools'),
            for (final (icon, title, detail, page) in [
              (
                Icons.history_toggle_off_rounded,
                'What if I had saved?',
                'Test a plan against the last year',
                const SimulatorPage(),
              ),
              (
                Icons.balance_rounded,
                'Rebalance',
                trades == 0
                    ? 'You are on target'
                    : '$trades ${trades == 1 ? 'coin is' : 'coins are'} off '
                          'target',
                const RebalancePage(),
              ),
              (
                Icons.request_quote_outlined,
                'Tax report',
                '${now.year}: ${context.watchPreferences().hideValues ? '••••' : market.money.signed(report.gain)}'
                    ' realised',
                const TaxPage(),
              ),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: AppCard(
                  onTap: () => context.push<void>(page),
                  child: Row(
                    children: [
                      Icon(icon, color: context.colors.primary, size: 26),
                      const SizedBox(width: Gap.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: context.text.titleSmall),
                            Muted(detail),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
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

class _PlanCard extends StatelessWidget {
  const _PlanCard(this.plan, {required this.market});

  final SavingsPlan plan;
  final Market market;

  @override
  Widget build(BuildContext context) {
    final purchases = context
        .watchTransactions()
        .where((t) => t.planId == plan.id)
        .toList();
    final spent = purchases.fold<double>(0, (s, t) => s + t.value + t.fee);
    final coins = purchases.fold<double>(0, (s, t) => s + t.amount);
    final value = coins * market.price(plan.coinId);
    return AppCard(
      onTap: () => context.push<void>(PlanFormPage(plan: plan)),
      child: Row(
        children: [
          CoinBadge(market.coin(plan.coinId)),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${market.money.value(plan.amount)} in ${plan.coinId}',
                  style: context.text.titleSmall,
                ),
                Muted(
                  plan.isPaused
                      ? '${plan.frequency.label} · paused'
                      : '${plan.frequency.label} · next '
                            '${Fmt.dayMonth(plan.nextDate)}',
                ),
                if (purchases.isNotEmpty)
                  Muted('${purchases.length} purchases so far'),
              ],
            ),
          ),
          if (spent > 0)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                PrivateMoney(value, style: context.text.titleSmall),
                Text(
                  signedPercent(value / spent - 1),
                  style: context.text.bodySmall?.copyWith(
                    color: trendColor(context, value - spent),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

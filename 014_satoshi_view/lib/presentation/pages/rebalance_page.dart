import 'package:satoshi_view/core/core.dart';

import '../../domain/rebalance.dart';
import '../portfolio_context.dart';
import '../widgets/common.dart';
import 'targets_page.dart';

/// Shows how far each coin drifted from its target and what to trade.
class RebalancePage extends StatelessWidget {
  const RebalancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final market = context.watchMarket();
    final targets = context.watch<CollectionCubit<Target>>().items;
    final steps = rebalance(
      values: {
        for (final p in context.watchLedger().positions)
          p.coinId: p.valueAt(market.price(p.coinId)),
      },
      targets: targets,
    );
    final trades = steps.where((s) => s.trade != 0).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rebalance'),
        actions: [
          IconButton(
            tooltip: 'Edit targets',
            onPressed: () => context.push<void>(const TargetsPage()),
            icon: const Icon(Icons.tune_rounded),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: steps.isEmpty || targets.isEmpty
          ? EmptyState(
              icon: Icons.balance_rounded,
              title: steps.isEmpty ? 'No coins yet' : 'No targets yet',
              message:
                  'Decide which share of the portfolio each coin should have.',
              actionLabel: steps.isEmpty ? null : 'Set targets',
              onAction: () => context.push<void>(const TargetsPage()),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                for (final s in steps)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.xl),
                    child: _DriftRow(s, market: market),
                  ),
                const SectionHeader(
                  'What to do',
                  padding: EdgeInsets.only(bottom: Gap.md),
                ),
                if (trades.isEmpty)
                  AppCard(
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: trendColor(context, 1),
                        ),
                        const SizedBox(width: Gap.md),
                        const Expanded(
                          child: Text(
                            'Every coin is within three points of its target. '
                            'Leave it alone.',
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  InfoCard(
                    rows: [
                      for (final s in trades)
                        InfoRow(
                          '${s.trade > 0 ? 'Buy' : 'Sell'} ${s.coinId}',
                          '${context.watchPreferences().hideValues ? '••••' : market.money.value(s.trade.abs())}'
                              ' (${coinAmount(s.trade.abs() / market.price(s.coinId), s.coinId)})',
                          color: trendColor(context, s.trade),
                        ),
                    ],
                  ),
                const SizedBox(height: Gap.md),
                const Muted(
                  'Coins within three points of their target are left out. '
                  'Selling can create taxable gains.',
                  maxLines: 3,
                ),
              ],
            ),
    );
  }
}

/// Current share as a bar with a marker at the target.
class _DriftRow extends StatelessWidget {
  const _DriftRow(this.step, {required this.market});

  final RebalanceStep step;
  final Market market;

  @override
  Widget build(BuildContext context) {
    final coin = market.coin(step.coinId);
    final tone = Color(coin?.color ?? 0xFF7D8590);
    return Column(
      children: [
        Row(
          children: [
            CoinBadge(coin, size: 32),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Text(
                coin?.name ?? step.coinId,
                style: context.text.titleSmall,
              ),
            ),
            Text(
              Fmt.percent(step.current, decimals: 1),
              style: context.text.titleSmall,
            ),
            const SizedBox(width: Gap.sm),
            Muted('target ${Fmt.percent(step.target)}'),
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) => SizedBox(
            height: 18,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Container(
                  height: 10,
                  decoration: BoxDecoration(
                    color: tone.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                Container(
                  height: 10,
                  width: constraints.maxWidth * step.current.clamp(0.0, 1.0),
                  decoration: BoxDecoration(
                    color: tone,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                Positioned(
                  left: ((constraints.maxWidth - 3) * step.target).clamp(
                    0,
                    constraints.maxWidth - 3,
                  ),
                  child: Container(
                    width: 3,
                    height: 18,
                    decoration: BoxDecoration(
                      color: context.colors.onSurface,
                      borderRadius: BorderRadius.circular(3),
                    ),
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

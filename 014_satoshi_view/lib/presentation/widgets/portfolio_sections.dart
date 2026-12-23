import 'package:satoshi_view/core/core.dart';

import '../../domain/coin.dart';
import '../../domain/ledger.dart';
import '../../domain/plan.dart';
import '../../domain/transaction.dart';
import '../pages/coin_page.dart';
import '../pages/tx_form_page.dart';
import '../portfolio_context.dart';
import 'common.dart';

/// Money put in, open and realised results.
class ResultCard extends StatelessWidget {
  const ResultCard({super.key, required this.ledger, required this.value});

  final Ledger ledger;
  final double value;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
    child: Row(
      children: [
        for (final (label, amount, signed) in [
          ('Cost basis', ledger.cost, false),
          ('Unrealised', value - ledger.cost, true),
          ('Realised', ledger.realisedGain, true),
        ])
          Expanded(
            child: Column(
              children: [
                Muted(label),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: PrivateMoney(
                    amount,
                    signed: signed,
                    style: context.text.titleSmall,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class CurveCard extends StatelessWidget {
  const CurveCard({
    super.key,
    required this.curve,
    required this.range,
    required this.onRange,
  });

  final List<double> curve;
  final ChartRange range;
  final ValueChanged<ChartRange> onRange;

  @override
  Widget build(BuildContext context) {
    final isHidden = context.watchPreferences().hideValues;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Value over time', style: context.text.titleSmall),
              ),
              if (!isHidden && curve.length > 1)
                PrivateMoney(
                  curve.last - curve.first,
                  signed: true,
                  style: context.text.labelLarge,
                ),
            ],
          ),
          const SizedBox(height: Gap.md),
          LineChart(values: curve, height: 120, color: context.colors.primary),
          const SizedBox(height: Gap.sm),
          RangeBar(selected: range, onSelected: onRange),
        ],
      ),
    );
  }
}

class RangeBar extends StatelessWidget {
  const RangeBar({super.key, required this.selected, required this.onSelected});

  final ChartRange selected;
  final ValueChanged<ChartRange> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final r in ChartRange.values)
        Expanded(
          child: Semantics(
            button: true,
            selected: r == selected,
            child: InkWell(
              borderRadius: BorderRadius.circular(99),
              onTap: () => onSelected(r),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: r == selected
                      ? context.colors.primary.withValues(alpha: 0.18)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  r.label,
                  style: context.text.labelLarge?.copyWith(
                    color: r == selected
                        ? context.colors.onSurface
                        : context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class PositionCard extends StatelessWidget {
  const PositionCard({super.key, required this.position, required this.market});

  final Position position;
  final Market market;

  @override
  Widget build(BuildContext context) {
    final coin = market.coin(position.coinId);
    final price = market.price(position.coinId);
    return AppCard(
      onTap: () => context.push<void>(CoinPage(coinId: position.coinId)),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          CoinBadge(coin),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coin?.name ?? position.coinId,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Muted(
                  context.watchPreferences().hideValues
                      ? market.money.price(price)
                      : coinAmount(position.amount, position.coinId),
                ),
              ],
            ),
          ),
          if (coin != null)
            SizedBox(
              width: 54,
              child: LineChart(
                values: coin.range(ChartRange.month, live: price),
                height: 28,
                fill: false,
                strokeWidth: 1.8,
                color: Color(coin.color),
              ),
            ),
          const SizedBox(width: Gap.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              PrivateMoney(
                position.valueAt(price),
                style: context.text.titleSmall,
              ),
              Text(
                signedPercent(position.returnAt(price)),
                style: context.text.bodySmall?.copyWith(
                  color: trendColor(context, position.profitAt(price)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Reminder to record a purchase of a savings plan.
class DuePlanCard extends StatelessWidget {
  const DuePlanCard(this.plan, {super.key});

  final SavingsPlan plan;

  Future<void> _skip(BuildContext context) async {
    final cubit = context.read<CollectionCubit<SavingsPlan>>();
    if (!await cubit.update(plan.advanced()) || !context.mounted) return;
    context.undoable('Skipped once', () => cubit.update(plan));
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watchMarket();
    final price = market.price(plan.coinId);
    return AppCard(
      color: context.colors.primary.withValues(alpha: 0.14),
      child: Column(
        children: [
          Row(
            children: [
              CoinBadge(market.coin(plan.coinId), size: 38),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${market.money.value(plan.amount)} of ${plan.coinId} '
                      'is due',
                      style: context.text.titleSmall,
                    ),
                    Muted(
                      '${plan.frequency.label} · about '
                      '${coinAmount(price <= 0 ? 0 : plan.amount / price, plan.coinId)}',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.md),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 42),
                  ),
                  onPressed: () => _skip(context),
                  child: const Text('Skip once'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 42)),
                  onPressed: price <= 0
                      ? null
                      : () => context.push<void>(
                          TxFormPage(
                            plan: plan,
                            draft: CoinTx(
                              id: '',
                              type: TxType.buy,
                              coinId: plan.coinId,
                              walletId: plan.walletId,
                              amount: plan.amount / price,
                              price: price,
                              date: DateTime.now(),
                              planId: plan.id,
                            ),
                          ),
                        ),
                  child: const Text('Record'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

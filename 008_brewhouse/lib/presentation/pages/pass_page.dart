import 'package:brewhouse/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/coffee_pass.dart';
import '../../domain/pickup_order.dart';
import '../actions.dart';
import '../formatting.dart';

class PassPage extends StatelessWidget {
  const PassPage({super.key});

  Future<void> _buy(BuildContext context, PassPlan plan) async {
    final confirmed = await context.confirm(
      title: 'Buy ${plan.title}?',
      message:
          '${usd(plan.price)} from your Brew card for '
          '${PassPlan.days} days. It does not renew by itself.',
      action: 'Buy',
    );
    if (!confirmed || !context.mounted) return;
    await context.buyPass(plan);
    if (context.mounted) context.toast('${plan.title} is yours');
  }

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final pass = context.watchPass();
    final balance = context.watchBalance();
    final orders = context.watch<CollectionCubit<PickupOrder>>().items;
    final queued = context.watch<CollectionCubit<CoffeePass>>().items.where(
      (p) => p.startsAt.isAfter(now),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Coffee pass')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          if (pass != null) _ActivePass(pass: pass, orders: orders, now: now),
          for (final next in queued)
            Padding(
              padding: const EdgeInsets.only(top: Gap.md),
              child: Text(
                '${next.plan.title} starts ${Fmt.dayMonth(next.startsAt)}.',
                style: context.text.bodyLarge,
              ),
            ),
          SectionHeader(pass == null ? 'Choose a pass' : 'Renew or switch'),
          for (final plan in PassPlan.values)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: _PlanCard(
                plan: plan,
                affordable: balance >= plan.price,
                onBuy: () => _buy(context, plan),
              ),
            ),
          Text(
            'One covered drink per calendar day at any store. Covered cups do '
            'not earn stamps. Food is not included.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivePass extends StatelessWidget {
  const _ActivePass({
    required this.pass,
    required this.orders,
    required this.now,
  });

  final CoffeePass pass;
  final List<PickupOrder> orders;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final used = pass.usedOn(now, orders);
    final left = pass.daysLeftAt(now);
    const ink = Colors.white;
    return AppCard(
      color: const Color(0xFF3A271D),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pass.plan.title,
                      style: context.text.headlineSmall?.copyWith(color: ink),
                    ),
                    Text(
                      used
                          ? "Today's cup is used. See you tomorrow."
                          : "Today's cup is waiting for you.",
                      style: context.text.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              ProgressRing(
                size: 72,
                thickness: 7,
                color: const Color(0xFFE8B873),
                value: left / PassPlan.days,
                child: Text(
                  '$left\ndays',
                  textAlign: TextAlign.center,
                  style: context.text.labelMedium?.copyWith(
                    color: ink,
                    height: 1.15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          // One dot per day of the pass.
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < PassPlan.days; i++)
                () {
                  final day = DateTime(
                    pass.startsAt.year,
                    pass.startsAt.month,
                    pass.startsAt.day + i,
                  );
                  final taken = pass.usedOn(day, orders);
                  return Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: taken
                          ? const Color(0xFFE8B873)
                          : day.isAfter(now)
                          ? Colors.white24
                          : Colors.white10,
                    ),
                  );
                }(),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Text(
            '${usd(pass.savedWith(orders))} of coffee so far, '
            'for ${usd(pass.plan.price)}',
            style: context.text.titleSmall?.copyWith(color: ink),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.affordable,
    required this.onBuy,
  });

  final PassPlan plan;
  final bool affordable;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Gap.sm,
      children: [
        Row(
          children: [
            Expanded(child: Text(plan.title, style: context.text.titleLarge)),
            Text(usdWhole(plan.price), style: context.text.titleLarge),
          ],
        ),
        Text(
          plan.detail,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: FilledButton.tonal(
            onPressed: affordable ? onBuy : null,
            child: Text(
              affordable
                  ? 'Buy with Brew card'
                  : 'Top up to at least ${usdWhole(plan.price)}',
            ),
          ),
        ),
      ],
    ),
  );
}

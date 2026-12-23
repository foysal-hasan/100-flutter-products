import 'package:brewhouse/core/core.dart';

import '../../domain/loyalty.dart';
import '../../domain/pickup_order.dart';
import '../formatting.dart';
import '../widgets/stamp_card.dart';
import 'order_page.dart';

class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Stamps')),
    body: CollectionView<PickupOrder>(
      builder: (context, orders) {
        final counted =
            orders
                .where((o) => Loyalty.earned(o) > 0 || Loyalty.spent(o) > 0)
                .toList()
              ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
        final saved = orders
            .where((o) => o.cancelledAt == null)
            .fold(0, (sum, o) => sum + o.rewardDiscount);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            StampCard(balance: Loyalty.balance(orders)),
            const SizedBox(height: Gap.md),
            Row(
              spacing: Gap.md,
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.coffee_rounded,
                    label: 'Stamps ever',
                    value:
                        '${orders.fold(0, (sum, o) => sum + Loyalty.earned(o))}',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    icon: Icons.redeem_rounded,
                    label: 'Free drinks worth',
                    value: usd(saved),
                  ),
                ),
              ],
            ),
            const SectionHeader('How it works'),
            for (final rule in const [
              'Every cup you pay for earns a stamp.',
              'Eight stamps buy any drink, as big as you like.',
              'Free cups and cups from a coffee pass earn nothing.',
              'Cancelling an order takes its stamps back.',
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 10,
                  children: [
                    Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: context.colors.primary,
                    ),
                    Expanded(child: Text(rule, style: context.text.bodyLarge)),
                  ],
                ),
              ),
            const SectionHeader('History'),
            for (final o in counted)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(o.usedReward ? 'Free drink' : 'Order ${o.code}'),
                subtitle: Text('${o.storeName}, ${dayLabel(o.placedAt)}'),
                trailing: Text(
                  [
                    if (Loyalty.spent(o) > 0) '-${Loyalty.spent(o)}',
                    if (Loyalty.earned(o) > 0) '+${Loyalty.earned(o)}',
                  ].join('  '),
                  style: context.text.titleMedium?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
                onTap: () => context.push<void>(OrderPage(id: o.id)),
              ),
          ],
        );
      },
    ),
  );
}

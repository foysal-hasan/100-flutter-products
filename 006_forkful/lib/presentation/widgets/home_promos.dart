import 'package:forkful/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/food_order.dart';
import '../../domain/voucher.dart';
import '../actions.dart';
import '../formatting.dart';
import '../pages/offers_page.dart';
import '../pages/order_page.dart';
import 'food_art.dart';
import 'ticker_builder.dart';

/// Shows the latest order that is still under way.
class ActiveOrderBanner extends StatelessWidget {
  const ActiveOrderBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<CollectionCubit<FoodOrder>>().items;
    return TickerBuilder(
      enabled: orders.any((o) => o.stageAt(Clock.now()).isActive),
      builder: (context) {
        final now = Clock.now();
        final order = orders.where((o) => o.stageAt(now).isActive).firstOrNull;
        if (order == null) return const SizedBox.shrink();
        final stage = order.stageAt(now);
        final onPrimary = context.colors.onPrimary;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: AppCard(
            color: context.colors.primary,
            padding: const EdgeInsets.all(14),
            onTap: () => context.push<void>(OrderPage(id: order.id)),
            child: Row(
              spacing: Gap.md,
              children: [
                Icon(
                  stage == OrderStage.onTheWay
                      ? Icons.delivery_dining_rounded
                      : Icons.soup_kitchen_rounded,
                  color: onPrimary,
                  size: 30,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.labelFor(stage),
                        style: context.text.titleMedium?.copyWith(
                          color: onPrimary,
                        ),
                      ),
                      Text(
                        order.restaurantName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(
                          color: onPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  stage == OrderStage.scheduled
                      ? Fmt.time(order.scheduledFor!)
                      : '${order.minutesLeftAt(now)} min',
                  style: context.text.titleLarge?.copyWith(color: onPrimary),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class OfferBanner extends StatelessWidget {
  const OfferBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final active =
        context
            .watch<CollectionCubit<Voucher>>()
            .items
            .where((v) => v.isActive(now))
            .toList()
          ..sort((a, b) => a.expiresAt.compareTo(b.expiresAt));
    if (active.isEmpty) return const SizedBox.shrink();
    final hero = active.firstWhere(
      (v) => v.kind == VoucherKind.percent,
      orElse: () => active.first,
    );
    final ink = context.colors.onTertiary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: AppCard(
        color: context.colors.tertiary,
        padding: EdgeInsets.zero,
        onTap: () => context.push<void>(const OffersPage()),
        child: SizedBox(
          height: 112,
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        hero.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleLarge?.copyWith(color: ink),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Code ${hero.code}. ${active.length} offers waiting',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(color: ink),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: 122,
                height: 112,
                child: FoodArt(
                  'pizza',
                  color: context.colors.tertiary,
                  scale: 1.12,
                  alignment: Alignment.centerRight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Recent distinct restaurants, ready to reorder in one tap.
class OrderAgainStrip extends StatelessWidget {
  const OrderAgainStrip({super.key, required this.orders});

  final List<FoodOrder> orders;

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final seen = <String>{};
    final recent = orders
        .where((o) => o.stageAt(now) == OrderStage.delivered)
        .where((o) => seen.add(o.restaurantId))
        .take(6)
        .toList();
    if (recent.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: SectionHeader('Order again'),
        ),
        SizedBox(
          height: 84,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: recent.length,
            separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
            itemBuilder: (context, i) {
              final order = recent[i];
              return SizedBox(
                width: 248,
                child: AppCard(
                  padding: const EdgeInsets.all(10),
                  onTap: () => context.orderAgain(order),
                  child: Row(
                    spacing: Gap.md,
                    children: [
                      SizedBox.square(
                        dimension: 62,
                        child: FoodArt(
                          order.items.first.art,
                          color: Color(order.color),
                          radius: 14,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              order.items.first.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleSmall,
                            ),
                            Text(
                              order.restaurantName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              '${order.itemCount} items  ·  ${usd(order.subtotal)}',
                              maxLines: 1,
                              style: context.text.labelSmall?.copyWith(
                                color: context.colors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

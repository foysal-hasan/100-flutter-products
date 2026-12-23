import 'package:brewhouse/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/menu_item.dart';
import '../../domain/pickup_order.dart';
import '../pages/order_page.dart';
import 'drink_art.dart';
import 'ticker_builder.dart';

/// The next order that is not collected yet.
class ActiveOrderCard extends StatelessWidget {
  const ActiveOrderCard({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<CollectionCubit<PickupOrder>>().items;
    final menu = context.watch<CollectionCubit<MenuItem>>();
    return TickerBuilder(
      enabled: orders.any((o) => o.stageAt(Clock.now()).isActive),
      builder: (context) {
        final now = Clock.now();
        final active = orders.where((o) => o.stageAt(now).isActive).toList()
          ..sort((a, b) => a.pickupAt.compareTo(b.pickupAt));
        final order = active.firstOrNull;
        if (order == null) return const SizedBox.shrink();
        final stage = order.stageAt(now);
        final ink = context.colors.onPrimary;
        final item = menu.byId(order.lines.first.itemId);
        final wait = order.pickupAt.difference(now).inMinutes + 1;
        return AppCard(
          color: context.colors.primary,
          padding: const EdgeInsets.all(12),
          onTap: () => context.push<void>(OrderPage(id: order.id)),
          child: Row(
            spacing: Gap.md,
            children: [
              if (item != null)
                SizedBox.square(
                  dimension: 68,
                  child: ItemArt(
                    item,
                    config: order.lines.first.config,
                    radius: 16,
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stage.label,
                      style: context.text.titleMedium?.copyWith(color: ink),
                    ),
                    Text(
                      '${order.code} at ${order.storeName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(color: ink),
                    ),
                    const SizedBox(height: 9),
                    LinearProgressIndicator(
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(6),
                      value: order.progressAt(now),
                      color: context.colors.tertiary,
                      backgroundColor: ink.withValues(alpha: 0.25),
                    ),
                  ],
                ),
              ),
              Text(
                stage == OrderStage.ready
                    ? 'Now'
                    : wait > 60
                    ? Fmt.time(order.pickupAt)
                    : '$wait min',
                style: context.text.titleLarge?.copyWith(color: ink),
              ),
            ],
          ),
        );
      },
    );
  }
}

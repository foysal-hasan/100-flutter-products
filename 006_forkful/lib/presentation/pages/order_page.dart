import 'package:forkful/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/food_order.dart';
import '../../domain/review.dart';
import '../../domain/rewards.dart';
import '../actions.dart';
import '../formatting.dart';
import '../widgets/option_row.dart';
import '../widgets/order_receipt.dart';
import '../widgets/order_timeline.dart';
import '../widgets/route_map.dart';
import '../widgets/ticker_builder.dart';
import 'help_page.dart';
import 'restaurant_page.dart';
import 'review_page.dart';

/// Live tracking while the order is under way, receipt afterwards.
class OrderPage extends StatelessWidget {
  const OrderPage({super.key, required this.id});

  final String id;

  Future<void> _cancel(BuildContext context, FoodOrder order) async {
    final confirmed = await context.confirm(
      title: 'Cancel this order?',
      message: '${usd(order.total)} goes back to ${order.payment}.',
      action: 'Cancel order',
    );
    if (!confirmed || !context.mounted) return;
    final now = Clock.now();
    if (!order.canCancelAt(now)) {
      context.toast('Too late, the kitchen has started cooking');
      return;
    }
    if (await context.cancelOrder(order, now) && context.mounted) {
      context.toast('Order cancelled and refunded');
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = context.select((CollectionCubit<FoodOrder> c) => c.byId(id));
    if (order == null) return Scaffold(appBar: AppBar());
    final review = context
        .watch<CollectionCubit<Review>>()
        .items
        .where((r) => r.orderId == order.id)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text('Order ${order.number}')),
      body: TickerBuilder(
        enabled: order.stageAt(Clock.now()).isActive,
        builder: (context) {
          final now = Clock.now();
          final stage = order.stageAt(now);
          return ListView(
            // Back to the top when the order finishes or is cancelled.
            key: ValueKey(stage.isActive),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              if (stage.isActive && !order.pickup) ...[
                RouteMap(progress: order.riderProgressAt(now)),
                const SizedBox(height: Gap.lg),
              ],
              _Headline(order: order, stage: stage, now: now),
              if (stage.isActive) ...[
                const SizedBox(height: Gap.lg),
                OrderTimeline(order: order, stage: stage),
              ],
              const SizedBox(height: Gap.lg),
              if (order.canCancelAt(now))
                OutlinedButton.icon(
                  onPressed: () => _cancel(context, order),
                  icon: const Icon(Icons.close_rounded),
                  label: const Text('Cancel order'),
                ),
              if (!stage.isActive)
                FilledButton.icon(
                  onPressed: () => context.orderAgain(order),
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Order again'),
                ),
              const SizedBox(height: Gap.lg),
              OptionGroupCard(
                children: [
                  OptionRow(
                    icon: Icons.storefront_rounded,
                    title: order.restaurantName,
                    subtitle: 'See the full menu',
                    onTap: () => context.push<void>(
                      RestaurantPage(id: order.restaurantId),
                    ),
                  ),
                  if (stage == OrderStage.delivered)
                    OptionRow(
                      icon: Icons.star_outline_rounded,
                      title: review == null
                          ? 'Rate this order'
                          : 'You gave ${review.stars} of 5 stars',
                      subtitle: review == null
                          ? 'Takes ten seconds'
                          : 'Tap to edit your review',
                      onTap: () => context.push<void>(
                        ReviewPage(order: order, existing: review),
                      ),
                    ),
                  if (order.issue != null)
                    OptionRow(
                      icon: Icons.verified_outlined,
                      title: '${order.issue} reported',
                      subtitle: '${usd(order.refunded)} was refunded',
                    )
                  else if (order.canReportAt(now))
                    OptionRow(
                      icon: Icons.support_agent_rounded,
                      title: 'Something wrong?',
                      subtitle: 'Get a refund for affected items',
                      onTap: () => context.push<void>(HelpPage(order: order)),
                    ),
                ],
              ),
              const SizedBox(height: Gap.lg),
              OrderReceipt(order: order),
            ],
          );
        },
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({
    required this.order,
    required this.stage,
    required this.now,
  });

  final FoodOrder order;
  final OrderStage stage;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(order.labelFor(stage), style: context.text.headlineSmall),
              Text(
                stage.isActive
                    ? order.detailFor(stage)
                    : '${dayLabel(order.placedAt)} at '
                          '${Fmt.time(order.placedAt)}',
                style: muted,
              ),
              if (stage == OrderStage.delivered)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Pill(
                    '${Rewards.pointsFor(order)} points earned',
                    icon: Icons.stars_rounded,
                  ),
                ),
            ],
          ),
        ),
        if (stage.isActive)
          Column(
            children: [
              Text(
                stage == OrderStage.scheduled
                    ? Fmt.time(order.scheduledFor!)
                    : '${order.minutesLeftAt(now)}',
                style: context.text.displaySmall?.copyWith(
                  color: context.colors.primary,
                ),
              ),
              Text(
                stage == OrderStage.scheduled
                    ? dayLabel(order.scheduledFor!)
                    : 'min',
                style: muted,
              ),
            ],
          ),
      ],
    );
  }
}

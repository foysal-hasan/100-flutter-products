import 'package:forkful/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/food_order.dart';
import '../actions.dart';
import '../formatting.dart';
import '../widgets/food_art.dart';
import 'insights_page.dart';
import 'order_page.dart';

enum _OrderFilter { all, active, delivered, cancelled }

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  _OrderFilter _filter = _OrderFilter.all;
  String _query = '';

  bool _matches(FoodOrder order, DateTime now) {
    final stage = order.stageAt(now);
    final q = _query.trim().toLowerCase();
    return switch (_filter) {
          _OrderFilter.all => true,
          _OrderFilter.active => stage.isActive,
          _OrderFilter.delivered => stage == OrderStage.delivered,
          _OrderFilter.cancelled => stage == OrderStage.cancelled,
        } &&
        (q.isEmpty ||
            order.number.toLowerCase().contains(q) ||
            order.restaurantName.toLowerCase().contains(q) ||
            order.items.any((i) => i.name.toLowerCase().contains(q)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Orders'),
      actions: [
        IconButton(
          tooltip: 'Spending insights',
          onPressed: () => context.push<void>(const InsightsPage()),
          icon: const Icon(Icons.insights_rounded),
        ),
      ],
    ),
    body: CollectionView<FoodOrder>(
      empty: EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No orders yet',
        message: 'Your receipts and live tracking will show up here.',
        actionLabel: 'Find something to eat',
        onAction: () => AppShell.goTo(context, 0),
      ),
      builder: (context, orders) {
        final now = Clock.now();
        final visible = orders.where((o) => _matches(o, now)).toList()
          ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            SearchField(
              hint: 'Restaurant, dish or order number',
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: Gap.md),
            ChoiceChips<_OrderFilter>(
              values: _OrderFilter.values,
              selected: _filter,
              labelOf: (f) => switch (f) {
                _OrderFilter.all => 'All',
                _OrderFilter.active => 'Active',
                _OrderFilter.delivered => 'Delivered',
                _OrderFilter.cancelled => 'Cancelled',
              },
              onSelected: (f) => setState(() => _filter = f),
            ),
            if (visible.isEmpty)
              const EmptyState(
                icon: Icons.manage_search_rounded,
                title: 'No orders match',
                message: 'Try another filter or a shorter search.',
              ),
            for (final (i, order) in visible.indexed) ...[
              if (i == 0 ||
                  visible[i - 1].placedAt.month != order.placedAt.month)
                SectionHeader(
                  Fmt.pattern('MMMM y', order.placedAt),
                  padding: const EdgeInsets.only(top: 20, bottom: 10),
                )
              else
                const SizedBox(height: Gap.md),
              _OrderCard(order),
            ],
          ],
        );
      },
    ),
  );
}

class _OrderCard extends StatelessWidget {
  const _OrderCard(this.order);

  final FoodOrder order;

  @override
  Widget build(BuildContext context) {
    final stage = order.stageAt(Clock.now());
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(OrderPage(id: order.id)),
      child: Row(
        spacing: Gap.md,
        children: [
          SizedBox.square(
            dimension: 64,
            child: FoodArt(
              order.items.first.art,
              color: Color(order.color),
              radius: 16,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order.restaurantName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall,
                      ),
                    ),
                    Text(usd(order.total), style: context.text.labelLarge),
                  ],
                ),
                Text(
                  order.items.map((i) => '${i.quantity} ${i.name}').join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: muted,
                ),
                Row(
                  children: [
                    Expanded(
                      child: stage == OrderStage.delivered
                          ? Text(dayLabel(order.placedAt), style: muted)
                          : Align(
                              alignment: Alignment.centerLeft,
                              child: Pill(
                                order.labelFor(stage),
                                color: stage == OrderStage.cancelled
                                    ? context.colors.onSurfaceVariant
                                    : null,
                              ),
                            ),
                    ),
                    if (!stage.isActive)
                      InkWell(
                        onTap: () => context.orderAgain(order),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Text(
                            'Reorder',
                            style: context.text.labelLarge?.copyWith(
                              color: context.colors.primary,
                            ),
                          ),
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

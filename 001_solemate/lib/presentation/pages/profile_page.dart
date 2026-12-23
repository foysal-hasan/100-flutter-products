import 'package:solemate/core/core.dart';

import '../../domain/address.dart';
import '../../domain/bookmark.dart';
import '../../domain/fit_profile.dart';
import '../../domain/order.dart';
import '../../domain/size_alert.dart';
import '../../domain/sneaker.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/product_thumb.dart';
import 'store_settings_page.dart';
import 'addresses_page.dart';
import 'alerts_page.dart';
import 'fit_page.dart';
import 'order_detail_page.dart';
import 'orders_page.dart';
import 'saved_page.dart';

/// Everything that belongs to the shopper.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final user = context.select((AccountCubit c) => c.state.user);
    final orders = context.watch<CollectionCubit<Order>>().items;
    final active = orders
        .where((o) => o.statusAt(now) == OrderStatus.active)
        .toList();
    final owned = orders
        .where((o) => o.statusAt(now) == OrderStatus.delivered)
        .fold<int>(0, (sum, o) => sum + o.itemCount);
    final fit = context.watch<CollectionCubit<FitProfile>>().items.firstOrNull;
    final alerts = context.watch<CollectionCubit<SizeAlert>>().items;
    final sneakers = context.watch<CollectionCubit<Sneaker>>();
    final ready = alerts.where((alert) {
      final shoe = sneakers.byId(alert.sneakerId);
      return shoe != null && alert.isReady(shoe, now);
    }).length;
    final saved = context.watch<CollectionCubit<SavedItem>>().items.length;
    final addresses = context.watch<CollectionCubit<Address>>().items;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Text('You'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const StoreSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          if (user != null)
            Row(
              spacing: 14,
              children: [
                Avatar(user.name, size: 60),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleLarge,
                      ),
                      Text(
                        '$owned ${owned == 1 ? 'pair' : 'pairs'} owned'
                        '${fit == null ? '' : ', wears ${context.sizes.format(fit.baseSize)}'}',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          if (active.isNotEmpty) ...[
            const SectionHeader('On the way'),
            for (final order in active)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: _ActiveOrder(order),
              ),
          ],
          const SizedBox(height: Gap.md),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                _Row(
                  Icons.receipt_long_outlined,
                  'Orders',
                  '${orders.length}',
                  const OrdersPage(),
                ),
                _Row(
                  Icons.favorite_border_rounded,
                  'Saved pairs',
                  '$saved',
                  const SavedPage(),
                ),
                _Row(
                  Icons.notifications_active_outlined,
                  'Size alerts',
                  ready == 0 ? '${alerts.length}' : '$ready back in stock',
                  const AlertsPage(),
                  isHighlighted: ready > 0,
                ),
                _Row(
                  Icons.straighten_rounded,
                  'Your fit',
                  fit == null
                      ? 'Not measured'
                      : '${fit.footLengthCm.toStringAsFixed(1)} cm',
                  const FitPage(),
                ),
                _Row(
                  Icons.location_on_outlined,
                  'Addresses',
                  '${addresses.length}',
                  const AddressesPage(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveOrder extends StatelessWidget {
  const _ActiveOrder(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) {
    final stage = order.stageAt(DateTime.now());
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(OrderDetailPage(orderId: order.id)),
      child: Row(
        spacing: Gap.md,
        children: [
          ProductThumb(productId: order.lines.first.productId, size: 60),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(stage.label, style: context.text.titleSmall),
                Text(
                  'Arrives ${Fmt.weekday(order.reachedAt(OrderStage.delivered))}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  spacing: 4,
                  children: [
                    for (final step in OrderStage.values)
                      Expanded(
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: step.index <= stage.index
                                ? context.colors.primary
                                : context.colors.outlineVariant,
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

class _Row extends StatelessWidget {
  const _Row(
    this.icon,
    this.label,
    this.value,
    this.page, {
    this.isHighlighted = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget page;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Text(
          value,
          style: context.text.bodyMedium?.copyWith(
            color: isHighlighted
                ? context.colors.primary
                : context.colors.onSurfaceVariant,
            fontWeight: isHighlighted ? FontWeight.w700 : null,
          ),
        ),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
    onTap: () => context.push<void>(page),
  );
}

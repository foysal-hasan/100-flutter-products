import 'package:gadgetry/core/core.dart';

import '../../domain/address.dart';
import '../../domain/gadget.dart';
import '../../domain/order.dart';
import '../../domain/trade_in.dart';
import '../widgets/store_widgets.dart';
import 'addresses_page.dart';
import 'orders_page.dart';
import 'price_alerts_page.dart';
import 'store_settings_page.dart';
import 'trade_in_page.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final user = context.select((AccountCubit c) => c.state.user);
    final orders = context.watch<CollectionCubit<Order>>().items;
    final gadgets = context.watch<CollectionCubit<Gadget>>();
    final alerts = context.watch<CollectionCubit<PriceAlert>>().items;
    final reached = alerts.where((a) {
      final gadget = gadgets.byId(a.id);
      return gadget != null && a.isReached(gadget);
    }).length;
    final credit = context
        .watch<CollectionCubit<TradeIn>>()
        .items
        .where((t) => t.statusAt(now) == TradeInStatus.ready)
        .fold<double>(0, (sum, t) => sum + t.value);
    final matched = orders.fold<double>(
      0,
      (sum, o) => sum + o.priceMatches.values.fold(0, (a, b) => a + b),
    );
    final rows = <(IconData, String, String, Widget)>[
      (
        Icons.receipt_long_outlined,
        'Orders',
        '${orders.length}',
        const OrdersPage(),
      ),
      (
        Icons.trending_down_rounded,
        'Price alerts',
        reached > 0 ? '$reached reached' : '${alerts.length}',
        const PriceAlertsPage(),
      ),
      (
        Icons.swap_horiz_rounded,
        'Trade-in',
        credit > 0 ? '${Fmt.money(credit, decimals: 0)} ready' : 'Get an offer',
        const TradeInPage(),
      ),
      (
        Icons.location_on_outlined,
        'Addresses',
        '${context.watch<CollectionCubit<Address>>().items.length}',
        const AddressesPage(),
      ),
      (Icons.settings_outlined, 'Settings', '', const StoreSettingsPage()),
    ];
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Text('Account'),
        actions: const [InboxButton(), SizedBox(width: 8)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Row(
            spacing: 14,
            children: [
              Avatar(user?.name ?? 'Guest', size: 56),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? 'Guest',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleLarge,
                    ),
                    Text(
                      user?.email ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          if (matched > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.lg),
              child: Text(
                '${Fmt.money(matched)} refunded by price match so far',
                style: context.text.titleSmall?.copyWith(
                  color: goodColor(context),
                ),
              ),
            ),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (icon, label, value, page) in rows)
                  ListTile(
                    leading: Icon(icon),
                    title: Text(label),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [
                        Text(value, style: context.text.bodyMedium),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                    onTap: () => context.push<void>(page),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

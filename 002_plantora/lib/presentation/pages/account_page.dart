import 'package:plantora/core/core.dart';

import '../../domain/address.dart';
import '../../domain/garden.dart';
import '../../domain/order.dart';
import '../../domain/product.dart';
import '../../domain/space.dart';
import 'addresses_page.dart';
import 'garden_settings_page.dart';
import 'orders_page.dart';
import 'spaces_page.dart';
import 'wish_list_page.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AccountCubit c) => c.state.user);
    final garden = context.watch<CollectionCubit<GardenPlant>>().items;
    final orders = context.watch<CollectionCubit<Order>>().items;
    final now = DateTime.now();
    final open = orders
        .where((o) => !o.isCancelled && !o.isDeliveredAt(now))
        .length;
    final rows = <(IconData, String, String, Widget)>[
      (
        Icons.local_shipping_outlined,
        'Orders',
        open > 0 ? '$open on the way' : '${orders.length}',
        const OrdersPage(),
      ),
      (
        Icons.favorite_border_rounded,
        'Wish list',
        '${context.watch<CollectionCubit<SavedItem>>().items.length}',
        const WishListPage(),
      ),
      (
        Icons.window_outlined,
        'Spaces',
        '${context.watch<CollectionCubit<Space>>().items.length}',
        const SpacesPage(),
      ),
      (
        Icons.location_on_outlined,
        'Addresses',
        '${context.watch<CollectionCubit<Address>>().items.length}',
        const AddressesPage(),
      ),
      (Icons.settings_outlined, 'Settings', '', const GardenSettingsPage()),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Row(
            spacing: Gap.lg,
            children: [
              Avatar(user?.name ?? 'Guest', size: 64),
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
                      '${garden.length} plants at home',
                      style: context.text.bodyLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                for (final (icon, label, value, page) in rows)
                  ListTile(
                    leading: Icon(icon, color: context.colors.primary),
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

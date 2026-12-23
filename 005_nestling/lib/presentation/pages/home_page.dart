import 'package:nestling/core/core.dart';

import '../../domain/address.dart';
import '../../domain/assembly.dart';
import '../../domain/furniture.dart';
import '../../domain/home_access.dart';
import '../../domain/order.dart';
import '../../domain/samples.dart';
import '../cubits/preferences_cubit.dart';
import '../home_desk.dart';
import '../widgets/home_widgets.dart';
import '../widgets/room_scene.dart';
import 'access_page.dart';
import 'addresses_page.dart';
import 'assembly_page.dart';
import 'home_settings_page.dart';
import 'order_detail_page.dart';
import 'orders_page.dart';
import 'samples_page.dart';
import 'saved_page.dart';

/// The customer's home: next delivery, assembly in progress and account.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final user = context.select((AccountCubit c) => c.state.user);
    final units = context.watch<PreferencesCubit>().state;
    final orders = context.watch<CollectionCubit<Order>>().items;
    final next =
        (orders.where((o) => !o.isCancelled && !o.isDeliveredAt(now)).toList()
              ..sort((a, b) => a.arrivesAt.compareTo(b.arrivesAt)))
            .firstOrNull;
    final catalog = watchCatalog(context);
    final progress = context.watch<CollectionCubit<AssemblyProgress>>();
    final toBuild = [
      for (final item in ownedItems(orders, now))
        if (catalog[item.furnitureId] case final piece?)
          if (piece.steps.isNotEmpty && !item.isBuiltByUs) (item, piece),
    ];
    final access = context
        .watch<CollectionCubit<HomeAccess>>()
        .items
        .firstOrNull;
    final rows = <(IconData, String, String, Widget)>[
      (
        Icons.local_shipping_outlined,
        'Orders',
        '${orders.length}',
        const OrdersPage(),
      ),
      (
        Icons.favorite_border_rounded,
        'Saved',
        '${context.watch<CollectionCubit<SavedItem>>().items.length}',
        const SavedPage(),
      ),
      (
        Icons.palette_outlined,
        'Samples',
        '${sentSwatches(context.watch<CollectionCubit<SampleBox>>().items).length}',
        const SamplesPage(),
      ),
      (
        Icons.door_front_door_outlined,
        'The way in',
        access == null ? 'Not measured' : '${units.length(access.doorCm)} door',
        const AccessPage(),
      ),
      (
        Icons.location_on_outlined,
        'Addresses',
        '${context.watch<CollectionCubit<Address>>().items.length}',
        const AddressesPage(),
      ),
      (Icons.settings_outlined, 'Settings', '', const HomeSettingsPage()),
    ];
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Text('${(user?.name ?? 'My').split(' ').first}\'s home'),
        actions: const [InboxButton(), SizedBox(width: 8)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          if (next != null) _NextDelivery(next),
          if (toBuild.isNotEmpty) const SectionHeader('Build and care'),
          for (final (item, piece) in toBuild)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _BuildTile(
                item,
                done: progress.byId(item.id)?.doneSteps.length ?? 0,
                steps: piece.steps.length,
              ),
            ),
          const SizedBox(height: Gap.lg),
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

class _NextDelivery extends StatelessWidget {
  const _NextDelivery(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) {
    final catalog = watchCatalog(context);
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(OrderDetailPage(orderId: order.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 130,
            child: RoomScene(
              [
                for (final line in order.lines.take(4))
                  ?catalog[line.furnitureId],
              ],
              radius: 14,
              finishes: {
                for (final line in order.lines) line.furnitureId: line.finish,
              },
            ),
          ),
          const SizedBox(height: Gap.md),
          Text(
            'We come ${Fmt.weekday(order.deliveryDay)}, ${order.window.label}',
            style: context.text.titleMedium,
          ),
          Text(
            '${order.lines.map((l) => l.name).join(', ')}, '
            '${order.level.label.toLowerCase()}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _BuildTile extends StatelessWidget {
  const _BuildTile(this.item, {required this.done, required this.steps});

  final OwnedItem item;
  final int done;
  final int steps;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(12),
    onTap: () => context.push<void>(AssemblyPage(itemId: item.id)),
    child: Row(
      spacing: Gap.md,
      children: [
        ProductThumb(furnitureId: item.furnitureId, finish: item.finish),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.name, style: context.text.titleSmall),
              Text(
                done == 0
                    ? '$steps steps, guide and spare parts'
                    : done >= steps
                    ? 'Built'
                    : 'Step ${done + 1} of $steps',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              if (done > 0 && done < steps) ...[
                const SizedBox(height: Gap.sm),
                LinearProgressIndicator(
                  value: done / steps,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(6),
                  color: context.colors.tertiary,
                  backgroundColor: context.colors.outlineVariant,
                ),
              ],
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );
}

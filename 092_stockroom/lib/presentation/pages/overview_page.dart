import 'package:stockroom/core/core.dart';

import '../../domain/movement.dart';
import '../../domain/product.dart';
import '../../domain/purchase_order.dart';
import '../../domain/report.dart';
import '../../domain/stock_count.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/flow_chart.dart';
import '../widgets/movement_tile.dart';
import 'counts_page.dart';
import 'inbox_page.dart';
import 'location_page.dart';
import 'movement_form_page.dart';
import 'movements_page.dart';
import 'orders_page.dart';
import 'reorder_page.dart';
import 'stockroom_settings_page.dart';

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context.select((AccountCubit c) => c.state.user?.name ?? '');
    return Scaffold(
      appBar: AppBar(
        title: const Text('StockRoom'),
        actions: [
          const InboxButton(),
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 4),
            child: Tooltip(
              message: 'Settings',
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => context.push<void>(const StockroomSettingsPage()),
                child: Avatar(name, size: 34),
              ),
            ),
          ),
        ],
      ),
      body: CollectionView<Product>(
        builder: (context, products) {
          final movements =
              context.watch<CollectionCubit<Movement>>().items.toList()
                ..sort((a, b) => b.date.compareTo(a.date));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            children: [
              _Hero(products),
              if (context.role.canOperate) ...[
                const SizedBox(height: 14),
                const _QuickActions(),
              ],
              const SectionHeader('To do'),
              _Todo(products),
              const SectionHeader('Locations'),
              RowGroup(
                children: [
                  for (final l
                      in context.watch<CollectionCubit<Location>>().items)
                    _LocationRow(l, products),
                ],
              ),
              const SectionHeader('This week'),
              AppCard(child: FlowChart(dailyFlow(movements, DateTime.now()))),
              SectionHeader(
                'Latest movements',
                actionLabel: 'View all',
                onAction: () => context.push<void>(const MovementsPage()),
              ),
              RowGroup(
                children: [for (final m in movements.take(4)) MovementTile(m)],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero(this.products);

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final value = products.fold<double>(0, (s, p) => s + p.costValue);
    final out = products.where((p) => p.isOut).length;
    final low = products.where((p) => p.isLow && !p.isOut).length;
    final healthy = products.length - out - low;
    const soft = Color(0xCCFFFFFF);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF134E4A),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Stock value at cost',
            style: context.text.labelLarge?.copyWith(color: soft),
          ),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(
              context.money(value),
              style: context.text.displaySmall?.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Row(
              spacing: 2,
              children: [
                for (final (count, color) in [
                  (healthy, const Color(0xFF2DD4BF)),
                  (low, const Color(0xFFFB923C)),
                  (out, const Color(0xFFF87171)),
                ])
                  if (count > 0)
                    Expanded(
                      flex: count,
                      child: Container(height: 10, color: color),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 18,
            runSpacing: 6,
            children: [
              for (final (label, color) in [
                ('$healthy healthy', const Color(0xFF2DD4BF)),
                ('$low low', const Color(0xFFFB923C)),
                ('$out out', const Color(0xFFF87171)),
              ])
                DefaultTextStyle.merge(
                  style: const TextStyle(color: Colors.white),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      CircleAvatar(radius: 4, backgroundColor: color),
                      Text(label),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) => Row(
    spacing: 10,
    children: [
      for (final (icon, label, page) in [
        for (final type in [
          MovementType.stockIn,
          MovementType.stockOut,
          MovementType.transfer,
        ])
          (type.icon, type.label, MovementFormPage(type: type)),
        (Icons.fact_check_outlined, 'Count', const CountsPage()),
      ])
        Expanded(
          child: AppCard(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
            onTap: () => context.push<void>(page),
            child: Column(
              spacing: 6,
              children: [
                Icon(icon, color: context.colors.primary),
                FittedBox(child: Text(label, style: context.text.labelMedium)),
              ],
            ),
          ),
        ),
    ],
  );
}

class _Todo extends StatelessWidget {
  const _Todo(this.products);

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final orders = context.watch<CollectionCubit<PurchaseOrder>>().items;
    final counts = context.watch<CollectionCubit<StockCount>>().items;
    final reorder = context.reorderPlanNow.values.expand((l) => l).length;
    final open = orders.where((o) => o.isOpen);
    final late = open.where((o) => o.isLate(now)).length;
    final counting = counts.where((c) => c.status == CountStatus.counting);
    final review = counts.where((c) => c.status == CountStatus.review);
    const chevron = Icon(Icons.chevron_right_rounded);
    return RowGroup(
      children: [
        InfoTile(
          leading: IconTile(
            Icons.shopping_cart_outlined,
            color: context.colors.tertiary,
          ),
          title: reorder == 0
              ? 'Nothing to reorder'
              : '${plural(reorder, 'item')} to reorder',
          subtitle: 'After open orders are counted in',
          trailing: chevron,
          onTap: () => context.push<void>(const ReorderPage()),
        ),
        InfoTile(
          leading: const IconTile(Icons.local_shipping_outlined),
          title: '${plural(open.length, 'delivery', 'deliveries')} expected',
          subtitle: late == 0 ? 'All on time' : '$late late',
          subtitleColor: late == 0 ? null : context.colors.error,
          trailing: chevron,
          onTap: () => AppShell.goTo(context, 2),
        ),
        InfoTile(
          leading: const IconTile(Icons.fact_check_outlined),
          title: '${plural(counting.length, 'count')} in progress',
          subtitle: '${review.length} waiting for review',
          trailing: chevron,
          onTap: () => context.push<void>(const CountsPage()),
        ),
      ],
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow(this.location, this.products);

  final Location location;
  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final value = products.fold<double>(
      0,
      (s, p) => s + p.at(location.id) * p.cost,
    );
    final items = products.where((p) => p.at(location.id) > 0).length;
    return InfoTile(
      leading: IconTile(location.kind.icon),
      title: location.name,
      subtitle: '${plural(items, 'item')} in stock',
      trailing: Text(
        context.money(value, decimals: 0),
        style: context.text.titleSmall,
      ),
      onTap: () => context.push<void>(LocationPage(locationId: location.id)),
    );
  }
}

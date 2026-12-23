import 'package:fleetview/core/core.dart';

import '../../domain/audit.dart';
import '../../domain/vehicle.dart';
import '../../domain/workshop.dart';
import '../fleet_scope.dart';
import '../widgets/fleet_widgets.dart';
import 'order_form_page.dart';
import 'vehicle_page.dart';
import '../widgets/activity_cards.dart';

/// Services coming up and the work orders in hand.
class WorkshopPage extends StatelessWidget {
  const WorkshopPage({super.key});

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final open = fleet.orders.where((o) => o.isOpen).toList();
    final done = fleet.orders.where((o) => !o.isOpen).toList()
      ..sort((a, b) => b.doneAt!.compareTo(a.doneAt!));
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Workshop'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Orders ${open.length}'),
              const Tab(text: 'Service plan'),
              const Tab(text: 'Done'),
            ],
          ),
        ),
        floatingActionButton: fleet.can(Permission.repair)
            ? FloatingActionButton.extended(
                heroTag: 'new_order',
                onPressed: () => context.push<void>(const OrderFormPage()),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Order'),
              )
            : null,
        body: TabBarView(
          children: [
            _Orders(open, emptyText: 'No open work orders'),
            const _ServicePlan(),
            _Orders(done, emptyText: 'Nothing finished yet'),
          ],
        ),
      ),
    );
  }
}

class _Orders extends StatelessWidget {
  const _Orders(this.orders, {required this.emptyText});

  final List<WorkOrder> orders;
  final String emptyText;

  @override
  Widget build(BuildContext context) => CollectionView<WorkOrder>(
    builder: (context, _) => orders.isEmpty
        ? EmptyState(icon: Icons.build_outlined, title: emptyText)
        : ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [for (final o in orders) OrderCard(o)],
          ),
  );
}

class _ServicePlan extends StatelessWidget {
  const _ServicePlan();

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final now = DateTime.now();
    final vehicles = [...fleet.vehicles]
      ..sort((a, b) => b.serviceUsed(now).compareTo(a.serviceUsed(now)));
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: vehicles.length,
      separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
      itemBuilder: (context, i) {
        final v = vehicles[i];
        final level = v.serviceLevel(now);
        final color = dueColor(context, level);
        final planned = fleet.orders
            .where((o) => o.vehicleId == v.id && o.isOpen && o.isService)
            .firstOrNull;
        return AppCard(
          onTap: () => context.push<void>(VehiclePage(id: v.id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(v.name, style: context.text.titleMedium),
                  ),
                  if (planned != null)
                    Pill('Order ${planned.id}')
                  else if (level != DueLevel.fine &&
                      fleet.can(Permission.repair))
                    TextButton(
                      onPressed: () => context.push<void>(
                        OrderFormPage(vehicleId: v.id, isService: true),
                      ),
                      child: const Text('Plan service'),
                    ),
                ],
              ),
              LinearProgressIndicator(
                value: v.serviceUsed(now),
                minHeight: 7,
                borderRadius: BorderRadius.circular(4),
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
              ),
              Text(
                '${v.kmToService < 0 ? '${fleet.distance(-v.kmToService)} overdue' : '${fleet.distance(v.kmToService)} left'}'
                ' · by ${Fmt.date(v.serviceBy)}',
                style: context.text.bodySmall?.copyWith(color: color),
              ),
            ],
          ),
        );
      },
    );
  }
}

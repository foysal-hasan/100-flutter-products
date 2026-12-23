import 'package:fuelmate/core/core.dart';

import '../../domain/costs.dart';
import '../../domain/fuel.dart';
import '../../domain/service.dart';
import '../../domain/trip.dart';
import '../../domain/vehicle.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/vehicle_view.dart';
import '../widgets/common.dart';
import '../widgets/vehicle_art.dart';
import 'document_form_page.dart';
import 'vehicle_form_page.dart';

/// One vehicle: its papers, lifetime numbers and details.
class VehiclePage extends StatelessWidget {
  const VehiclePage({super.key, required this.vehicleId});

  final String vehicleId;

  Future<void> _delete(BuildContext context, VehicleView view) async {
    final confirmed = await context.confirm(
      title: 'Delete ${view.vehicle.name}?',
      message:
          'Its fuel log, expenses, trips, reminders and documents are deleted '
          'too. This cannot be undone.',
      action: 'Delete',
    );
    if (!confirmed || !context.mounted) return;
    final fills = context.read<CollectionCubit<FillUp>>();
    final expenses = context.read<CollectionCubit<Expense>>();
    final tasks = context.read<CollectionCubit<ServiceTask>>();
    final records = context.read<CollectionCubit<ServiceRecord>>();
    final trips = context.read<CollectionCubit<Trip>>();
    final documents = context.read<CollectionCubit<VehicleDocument>>();
    final vehicles = context.read<CollectionCubit<Vehicle>>();
    context.pop<void>();
    for (final item in view.fills) {
      await fills.remove(item.id);
    }
    for (final item in view.expenses) {
      await expenses.remove(item.id);
    }
    for (final item in view.tasks) {
      await tasks.remove(item.id);
    }
    for (final item in view.records) {
      await records.remove(item.id);
    }
    for (final item in view.trips) {
      await trips.remove(item.id);
    }
    for (final item in view.documents) {
      await documents.remove(item.id);
    }
    await vehicles.remove(view.vehicle.id);
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = context.select(
      (CollectionCubit<Vehicle> c) =>
          c.state.items.where((v) => v.id == vehicleId).firstOrNull,
    );
    if (vehicle == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.no_crash_outlined,
          title: 'This vehicle was deleted',
        ),
      );
    }
    final view = context.watchView(vehicle);
    final prefs = context.prefs;
    final units = prefs.units;
    final driven = view.odometer - vehicle.startOdometer;
    final average = view.average;
    final perKm = view.centsPerKm;
    return Scaffold(
      appBar: AppBar(
        title: Text(vehicle.name),
        actions: [
          IconButton(
            tooltip: 'Edit vehicle',
            onPressed: () =>
                context.push<void>(VehicleFormPage(vehicle: vehicle)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete vehicle',
            onPressed: () => _delete(context, view),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          Container(
            height: 160,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Color(vehicle.colorValue).withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(18),
            ),
            child: VehicleArt(
              kind: vehicle.body,
              color: Color(vehicle.colorValue),
              width: 240,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '${vehicle.model}, ${vehicle.year}',
            style: context.text.titleLarge,
          ),
          Text(
            '${vehicle.plate}, ${vehicle.fuel.label.toLowerCase()}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          SectionHeader(
            'Documents',
            actionLabel: 'Add',
            onAction: () =>
                context.push<void>(DocumentFormPage(vehicleId: vehicle.id)),
          ),
          if (view.documents.isEmpty)
            Text(
              'Add insurance or inspection dates to be warned in time.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  for (final (i, document) in view.documents.indexed) ...[
                    if (i > 0) const Divider(indent: 16),
                    _DocumentTile(document: document, now: view.now),
                  ],
                ],
              ),
            ),
          const SectionHeader('Since tracking began'),
          FactCard(
            children: [
              FactRow('Driven', units.distance(driven)),
              FactRow('Spent', prefs.money(totalOf(view.costs))),
              if (perKm != null)
                FactRow(
                  'Per ${units.distanceUnit}',
                  prefs.money(units.distanceToKm(1) * perKm),
                ),
              if (average != null)
                FactRow('Average', units.consumption(average, vehicle.fuel)),
              FactRow(
                vehicle.fuel.isElectric ? 'Battery' : 'Tank',
                units.volume(vehicle.capacity, vehicle.fuel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({required this.document, required this.now});

  final VehicleDocument document;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final days = document.daysLeft(now);
    final tone = days < 0
        ? context.colors.error
        : days <= context.prefs.warnDays
        ? readable(context, warnColor)
        : context.colors.onSurfaceVariant;
    return ListTile(
      title: Text(document.kind.label),
      subtitle: Text('${document.issuer}, ${document.number}'),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(Fmt.date(document.expiresOn), style: context.text.titleSmall),
          Text(
            days < 0
                ? 'Expired'
                : days == 0
                ? 'Last day'
                : '$days days left',
            style: context.text.labelMedium?.copyWith(color: tone),
          ),
        ],
      ),
      onTap: () => context.push<void>(
        DocumentFormPage(vehicleId: document.vehicleId, document: document),
      ),
    );
  }
}

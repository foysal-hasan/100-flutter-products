import 'package:fuelmate/core/core.dart';

import '../../domain/vehicle.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/vehicle_view.dart';
import '../widgets/vehicle_art.dart';
import 'settings_page.dart';
import 'vehicle_form_page.dart';
import 'vehicle_page.dart';

class GaragePage extends StatelessWidget {
  const GaragePage({super.key});

  @override
  Widget build(BuildContext context) {
    final activeId = context.watchVehicle()?.vehicle.id;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Garage'),
        actions: [
          IconButton(
            tooltip: 'Add vehicle',
            onPressed: () => context.push<void>(const VehicleFormPage()),
            icon: const Icon(Icons.add_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const ProductSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: CollectionView<Vehicle>(
        empty: EmptyState(
          icon: Icons.garage_outlined,
          title: 'Your garage is empty',
          message: 'Add a vehicle to start its log.',
          actionLabel: 'Add vehicle',
          onAction: () => context.push<void>(const VehicleFormPage()),
        ),
        builder: (context, vehicles) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: vehicles.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) => _VehicleCard(
            view: context.watchView(vehicles[i]),
            isActive: vehicles[i].id == activeId,
          ),
        ),
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.view, required this.isActive});

  final VehicleView view;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final vehicle = view.vehicle;
    final prefs = context.prefs;
    final average = view.average;
    final alerts = view.notices(prefs).length;
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(VehiclePage(vehicleId: vehicle.id)),
      child: Column(
        children: [
          Container(
            height: 128,
            alignment: Alignment.center,
            color: Color(vehicle.colorValue).withValues(alpha: 0.10),
            child: VehicleArt(
              kind: vehicle.body,
              color: Color(vehicle.colorValue),
              width: 190,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 10, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(vehicle.name, style: context.text.titleLarge),
                      Text(
                        '${vehicle.plate}, ${prefs.units.distance(view.odometer)}'
                        '${average == null ? '' : ', ${prefs.units.consumption(average, vehicle.fuel)}'}',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      if (alerts > 0) ...[
                        const SizedBox(height: 8),
                        Pill(
                          '$alerts ${alerts == 1 ? 'alert' : 'alerts'}',
                          color: context.colors.error,
                        ),
                      ],
                    ],
                  ),
                ),
                isActive
                    ? const Padding(
                        padding: EdgeInsets.only(right: 6),
                        child: Pill('In use', icon: Icons.check_rounded),
                      )
                    : TextButton(
                        onPressed: () => context
                            .read<PrefsCubit>()
                            .selectVehicle(vehicle.id),
                        child: const Text('Use'),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

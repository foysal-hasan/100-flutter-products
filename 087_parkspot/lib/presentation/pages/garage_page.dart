import 'package:parkspot/core/core.dart';

import '../../domain/lot.dart';
import '../../domain/session.dart';
import '../../domain/vehicle.dart';
import '../../domain/wallet.dart';
import '../widgets/common.dart';
import '../widgets/vehicle_art.dart';
import 'pass_page.dart';
import 'settings_page.dart';
import 'vehicle_form_page.dart';

/// Vehicles and monthly passes.
class GaragePage extends StatelessWidget {
  const GaragePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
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
        icon: Icons.no_crash_outlined,
        title: 'No vehicles yet',
        message: 'Add a plate so car parks can recognise you.',
        actionLabel: 'Add vehicle',
        onAction: () => context.push<void>(const VehicleFormPage()),
      ),
      builder: (context, all) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          for (final vehicle in sortedVehicles(all))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _VehicleCard(vehicle: vehicle),
            ),
          const _PassSection(),
        ],
      ),
    ),
  );
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final sessions = context.watch<CollectionCubit<ParkingSession>>().items;
    final mine = sessions.where((s) => s.plate == vehicle.plate);
    final active = mine.where((s) => s.isActive).firstOrNull;
    final visits = mine.where((s) => !s.isActive).length;
    return AppCard(
      onTap: () => context.push<void>(VehicleFormPage(vehicle: vehicle)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        vehicle.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium,
                      ),
                    ),
                    if (vehicle.isDefault) ...[
                      const SizedBox(width: 8),
                      const Pill('Default'),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                PlateTag(vehicle.plate),
                const SizedBox(height: 8),
                Text(
                  active == null
                      ? '$visits ${visits == 1 ? 'visit' : 'visits'}'
                            '${vehicle.isElectric ? ', electric' : ''}'
                            '${vehicle.hasBadge ? ', badge holder' : ''}'
                      : 'Parked at ${active.lotName}',
                  style: context.text.bodySmall?.copyWith(
                    color: active == null
                        ? context.colors.onSurfaceVariant
                        : readable(context, freeColor),
                  ),
                ),
              ],
            ),
          ),
          VehicleArt(
            kind: vehicle.kind,
            color: Color(vehicle.colorValue),
            width: 112,
          ),
        ],
      ),
    );
  }
}

class _PassSection extends StatelessWidget {
  const _PassSection();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final passes = [...context.watch<CollectionCubit<ParkingPass>>().items]
      ..sort((a, b) => b.until.compareTo(a.until));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Monthly passes'),
        if (passes.isEmpty)
          Text(
            'Park often in one place? Open a car park to buy a pass.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          )
        else
          Card(
            child: Column(
              children: [
                for (final (i, pass) in passes.indexed) ...[
                  if (i > 0) const Divider(indent: 56),
                  ListTile(
                    leading: Icon(
                      Icons.confirmation_number_outlined,
                      color: pass.isActiveAt(now)
                          ? context.colors.primary
                          : context.colors.onSurfaceVariant,
                    ),
                    title: Text(pass.lotName),
                    subtitle: Text(
                      now.isBefore(pass.from)
                          ? '${pass.plate}, from ${Fmt.date(pass.from)}'
                          : pass.isActiveAt(now)
                          ? '${pass.plate}, until ${Fmt.date(pass.until)}'
                          : '${pass.plate}, ended ${Fmt.date(pass.until)}',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      final lot = context
                          .read<CollectionCubit<ParkingLot>>()
                          .byId(pass.lotId);
                      if (lot != null) context.push<void>(PassPage(lot: lot));
                    },
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

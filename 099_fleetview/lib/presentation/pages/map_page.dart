import 'package:fleetview/core/core.dart';

import '../../domain/trip.dart';
import '../../domain/vehicle.dart';
import '../fleet_scope.dart';
import '../widgets/district_map.dart';
import '../widgets/fleet_widgets.dart';
import '../widgets/tone.dart';
import 'alerts_page.dart';
import 'fleet_settings.dart';
import 'trip_page.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  VehicleState? _state;
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final visible = fleet.vehicles
        .where((v) => _state == null || fleet.stateOf(v) == _state)
        .toList();
    final selected = visible.where((v) => v.id == _selected).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: const Text('FleetView'),
        actions: [
          IconButton(
            tooltip: 'Alerts',
            onPressed: () => context.push<void>(const AlertsPage()),
            icon: Badge.count(
              count: fleet.unseenAlerts,
              isLabelVisible: fleet.unseenAlerts > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const FleetSettings()),
            icon: Avatar(fleet.myName, size: 30),
          ),
          const SizedBox(width: Gap.xs),
        ],
      ),
      body: CollectionView<Vehicle>(
        builder: (context, _) => Column(
          children: [
            Expanded(
              flex: 6,
              child: DistrictMap(
                vehicles: visible,
                selectedId: selected?.id,
                onTap: (v) =>
                    setState(() => _selected = v.id == _selected ? null : v.id),
              ),
            ),
            if (selected != null)
              _SelectedPanel(
                selected,
                onClose: () => setState(() => _selected = null),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: ChoiceChips<VehicleState?>(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  values: const [null, ...VehicleState.values],
                  selected: _state,
                  labelOf: (s) =>
                      '${s?.label ?? 'All'} '
                      '${fleet.vehicles.where((v) => s == null || fleet.stateOf(v) == s).length}',
                  onSelected: (s) => setState(() => _state = s),
                ),
              ),
              Expanded(
                flex: 4,
                child: visible.isEmpty
                    ? const Center(child: Text('No vehicles in this state'))
                    : ListView.builder(
                        itemCount: visible.length,
                        itemBuilder: (_, i) => VehicleRow(visible[i]),
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SelectedPanel extends StatelessWidget {
  const _SelectedPanel(this.vehicle, {required this.onClose});

  final Vehicle vehicle;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final trip = activeTrip(vehicle.id, fleet.trips);
    final now = DateTime.now();
    final next =
        (fleet.trips
                .where(
                  (t) =>
                      t.vehicleId == vehicle.id &&
                      t.status == TripStatus.planned,
                )
                .toList()
              ..sort((a, b) => a.departAt.compareTo(b.departAt)))
            .firstOrNull;
    final shown = trip ?? next;
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        border: Border(top: BorderSide(color: context.colors.outlineVariant)),
      ),
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: VehicleRow(vehicle)),
              IconButton(
                tooltip: 'Close',
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Text(
                  '${fleet.driverName(vehicle.driverId)} · '
                  '${fleet.distance(vehicle.odometer)} · '
                  '${vehicle.kmToService < 0 ? 'service overdue' : 'service in ${fleet.distance(vehicle.kmToService)}'}',
                  style: context.text.bodyMedium,
                ),
                if (trip != null)
                  LinearProgressIndicator(
                    value: trip.progress(now),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                    color: context.tone(trip.status.color),
                    backgroundColor: context.colors.outlineVariant,
                  ),
                if (shown == null)
                  const Text('No trips planned.')
                else
                  FilledButton(
                    onPressed: () => context.push<void>(TripPage(id: shown.id)),
                    child: Text(
                      trip != null
                          ? 'Trip ${trip.id}, ${Fmt.percent(trip.progress(now))} done'
                          : 'Next trip ${Fmt.pattern('EEE HH:mm', shown.departAt)}',
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

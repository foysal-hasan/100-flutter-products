import 'package:parkspot/core/core.dart';

import '../../domain/lot.dart';
import '../../domain/pricing.dart';
import '../../domain/session.dart';
import '../../domain/vehicle.dart';
import '../cubits/parking_desk.dart';
import 'common.dart';

/// Starts a pay-as-you-go session. Pops with the new session.
class StartSheet extends StatefulWidget {
  const StartSheet({super.key, required this.lot, this.bay});

  final ParkingLot lot;

  /// Null picks the best free bay for the vehicle.
  final int? bay;

  @override
  State<StartSheet> createState() => _StartSheetState();
}

class _StartSheetState extends State<StartSheet> {
  static const _spans = [30, 60, 120, 240, 480];

  String? _vehicleId;
  int _minutes = 120;
  bool _isBusy = false;

  Future<void> _start(Vehicle vehicle, int bay) async {
    setState(() => _isBusy = true);
    final desk = ParkingDesk.of(context);
    final started = await desk.start(
      widget.lot,
      vehicle,
      bay,
      planned: Duration(minutes: _minutes),
    );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (started) context.pop(desk.activeFor(vehicle.plate));
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = sortedVehicles(
      context.watch<CollectionCubit<Vehicle>>().items,
    );
    context.watch<CollectionCubit<ParkingSession>>();
    final desk = ParkingDesk.of(context);
    final vehicle =
        vehicles.where((v) => v.id == _vehicleId).firstOrNull ??
        vehicles.where((v) => desk.activeFor(v.plate) == null).firstOrNull ??
        vehicles.firstOrNull;
    final bay = widget.bay ?? (vehicle == null ? null : _suggest(vehicle));
    final active = vehicle == null ? null : desk.activeFor(vehicle.plate);
    final hasPass =
        vehicle != null && desk.hasPass(widget.lot.id, vehicle.plate);
    final price = hasPass
        ? 0
        : parkingCents(
            Duration(minutes: _minutes),
            hourlyCents: widget.lot.hourlyCents,
            dailyCapCents: widget.lot.dailyCapCents,
          );
    final problem = vehicle == null
        ? 'Add a vehicle in the Garage tab first.'
        : active != null
        ? '${vehicle.name} is already parked at ${active.lotName}.'
        : bay == null
        ? 'No free bay suits this vehicle.'
        : widget.lot.bayRestriction(bay, vehicle);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          bay == null
              ? 'Park at ${widget.lot.name}'
              : 'Bay ${ParkingLot.bayLabel(bay)}, ${widget.lot.name}',
          style: context.text.headlineSmall,
        ),
        Text(
          widget.bay == null && bay != null
              ? 'Best free bay for this vehicle'
              : 'Your choice of bay',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        if (vehicles.isNotEmpty)
          VehicleChoice(
            vehicles: vehicles,
            selected: vehicle,
            onSelected: (v) => setState(() => _vehicleId = v.id),
          ),
        const SizedBox(height: 18),
        Text('Back in about', style: context.text.titleMedium),
        const SizedBox(height: 8),
        ChoiceChips<int>(
          values: _spans,
          selected: _minutes,
          labelOf: (m) => spanLabel(Duration(minutes: m)),
          onSelected: (m) => setState(() => _minutes = m),
        ),
        const SizedBox(height: 16),
        FactRow(
          hasPass ? 'Covered by your pass' : 'Estimated price',
          money(price),
          isStrong: true,
        ),
        Text(
          'You pay for the time you use, by the quarter hour.',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        if (problem != null) ...[
          const SizedBox(height: 10),
          Text(problem, style: TextStyle(color: context.colors.error)),
        ],
        const SizedBox(height: 16),
        FilledButton(
          onPressed: problem != null || _isBusy
              ? null
              : () => _start(vehicle!, bay!),
          child: const Text('Start parking'),
        ),
      ],
    );
  }

  int? _suggest(Vehicle vehicle) => widget.lot.suggestBay(
    vehicle,
    alsoTaken: {
      for (final s in context.read<CollectionCubit<ParkingSession>>().items)
        if (s.isActive && s.lotId == widget.lot.id) s.bay,
    },
  );
}

import 'dart:async';

import 'package:fleetview/core/core.dart';

import '../../domain/geo.dart';
import '../../domain/trip.dart';
import '../../domain/vehicle.dart';
import '../fleet_scope.dart';
import 'district_painter.dart';

/// Live district map. Vehicles on a trip move along their route.
class DistrictMap extends StatefulWidget {
  const DistrictMap({
    super.key,
    required this.vehicles,
    this.selectedId,
    this.onTap,
    this.trip,
  });

  final List<Vehicle> vehicles;
  final String? selectedId;
  final ValueChanged<Vehicle>? onTap;

  /// Route to draw even when no vehicle is selected.
  final Trip? trip;

  @override
  State<DistrictMap> createState() => _DistrictMapState();
}

class _DistrictMapState extends State<DistrictMap> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final now = DateTime.now();
    final trip =
        widget.trip ??
        (widget.selectedId == null
            ? null
            : activeTrip(widget.selectedId!, fleet.trips));
    final parked = <String, int>{};
    return ClipRect(
      child: LayoutBuilder(
        builder: (context, box) {
          Offset at(Point p) => Offset(p.x * box.maxWidth, p.y * box.maxHeight);
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: DistrictPainter(
                    dark: Theme.of(context).brightness == Brightness.dark,
                    label: context.text.labelSmall!,
                    accent: context.colors.primary,
                    path: trip?.path ?? const [],
                    progress: trip?.progress(now) ?? 0,
                  ),
                ),
              ),
              for (final v in widget.vehicles)
                () {
                  final state = fleet.stateOf(v);
                  final position = at(vehiclePosition(v, fleet.trips, now));
                  // Vehicles parked at one place stand side by side.
                  final row = state == VehicleState.moving
                      ? 0
                      : parked.update(
                          v.placeId,
                          (n) => n + 1,
                          ifAbsent: () => 0,
                        );
                  final selected = v.id == widget.selectedId;
                  final size = selected ? 42.0 : 32.0;
                  return Positioned(
                    left: (position.dx - size / 2 + row * 20).clamp(
                      0,
                      box.maxWidth - size,
                    ),
                    top: (position.dy - size / 2 + row * 14).clamp(
                      0,
                      box.maxHeight - size,
                    ),
                    child: _Marker(
                      vehicle: v,
                      state: state,
                      size: size,
                      selected: selected,
                      onTap: widget.onTap == null
                          ? null
                          : () => widget.onTap!(v),
                    ),
                  );
                }(),
            ],
          );
        },
      ),
    );
  }
}

class _Marker extends StatelessWidget {
  const _Marker({
    required this.vehicle,
    required this.state,
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final Vehicle vehicle;
  final VehicleState state;
  final double size;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: vehicle.name,
    child: Material(
      color: state.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.white, width: selected ? 3 : 1.5),
      ),
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox.square(
          dimension: size,
          child: Icon(
            vehicle.kind.icon,
            size: size * 0.56,
            color: Colors.white,
          ),
        ),
      ),
    ),
  );
}

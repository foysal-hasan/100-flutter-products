import 'package:fleetview/core/core.dart';

import '../../domain/geo.dart';
import '../../domain/trip.dart';
import '../../domain/vehicle.dart';
import '../fleet_scope.dart';
import '../pages/vehicle_page.dart';
import 'tone.dart';

Color dueColor(BuildContext context, DueLevel level) =>
    context.tone(switch (level) {
      DueLevel.fine => const Color(0xFF15803D),
      DueLevel.soon => const Color(0xFFB45309),
      DueLevel.overdue => const Color(0xFFDC2626),
    });

/// Licence plate.
class Plate extends StatelessWidget {
  const Plate(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF7D6),
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: const Color(0xFF1F2937), width: 1.2),
    ),
    child: Text(
      text,
      style: context.text.labelMedium?.copyWith(
        color: const Color(0xFF111827),
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    ),
  );
}

class VehicleIcon extends StatelessWidget {
  const VehicleIcon(this.vehicle, {super.key, this.size = 46});

  final Vehicle vehicle;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = context.tone(Fleet.watch(context).stateOf(vehicle).color);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      child: Icon(vehicle.kind.icon, color: color, size: size * 0.52),
    );
  }
}

class VehicleRow extends StatelessWidget {
  const VehicleRow(this.vehicle, {super.key, this.onTap});

  final Vehicle vehicle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final state = fleet.stateOf(vehicle);
    final trip = activeTrip(vehicle.id, fleet.trips);
    final low = vehicle.fuel < 0.15;
    return InkWell(
      onTap: onTap ?? () => context.push<void>(VehiclePage(id: vehicle.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          spacing: 14,
          children: [
            VehicleIcon(vehicle),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      Flexible(
                        child: Text(
                          vehicle.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleMedium,
                        ),
                      ),
                      Plate(vehicle.plate),
                    ],
                  ),
                  Text(
                    trip == null
                        ? '${state.label} at ${place(vehicle.placeId).name}'
                        : 'To ${place(trip.toId).name}, '
                              '${Fmt.time(trip.arriveAt)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 5,
              children: [
                Text(
                  Fmt.percent(vehicle.fuel),
                  style: context.text.labelLarge?.copyWith(
                    color: low ? context.colors.error : null,
                  ),
                ),
                SizedBox(
                  width: 44,
                  child: LinearProgressIndicator(
                    value: vehicle.fuel,
                    minHeight: 5,
                    borderRadius: BorderRadius.circular(3),
                    color: low ? context.colors.error : context.colors.primary,
                    backgroundColor: context.colors.outlineVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Label and value on one line.
class InfoRow extends StatelessWidget {
  const InfoRow(
    this.label,
    this.value, {
    super.key,
    this.color,
    this.strong = false,
  });

  final String label;
  final String value;
  final Color? color;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      spacing: Gap.md,
      children: [
        Expanded(
          child: Text(
            label,
            style: strong ? context.text.titleMedium : context.text.bodyMedium,
          ),
        ),
        Text(value, style: context.text.titleSmall?.copyWith(color: color)),
      ],
    ),
  );
}

/// Shown when the current role may not use a page's actions.
class RoleNotice extends StatelessWidget {
  const RoleNotice(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.md),
    child: Row(
      spacing: 8,
      children: [
        Icon(
          Icons.lock_outline_rounded,
          size: 17,
          color: context.colors.onSurfaceVariant,
        ),
        Expanded(
          child: Text(
            message,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    ),
  );
}

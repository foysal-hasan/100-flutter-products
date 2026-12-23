import 'package:fleetview/core/core.dart';

import '../../domain/geo.dart';
import '../../domain/trip.dart';
import '../../domain/workshop.dart';
import '../../domain/costs.dart';
import '../fleet_scope.dart';
import '../pages/order_page.dart';
import '../pages/trip_page.dart';
import 'tone.dart';

class TripCard extends StatelessWidget {
  const TripCard(this.trip, {super.key});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final now = DateTime.now();
    final late = trip.isLate(now);
    final color = context.tone(
      late ? const Color(0xFFDC2626) : trip.status.color,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        onTap: () => context.push<void>(TripPage(id: trip.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '#${trip.id} · ${fleet.vehicleName(trip.vehicleId)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
                Pill(late ? 'Late' : trip.status.label, color: color),
              ],
            ),
            Row(
              spacing: 8,
              children: [
                Flexible(
                  child: Text(
                    place(trip.fromId).name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                ),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 17,
                  color: context.colors.primary,
                ),
                Flexible(
                  child: Text(
                    place(trip.toId).name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                ),
              ],
            ),
            if (trip.status == TripStatus.driving)
              LinearProgressIndicator(
                value: trip.progress(now),
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
                color: color,
                backgroundColor: color.withValues(alpha: 0.18),
              ),
            Text(
              '${Fmt.pattern('EEE d MMM', trip.departAt)}, '
              '${Fmt.time(trip.startedAt ?? trip.departAt)} to '
              '${Fmt.time(trip.arriveAt)} · ${fleet.distance(trip.km)} · '
              '${fleet.driverName(trip.driverId)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class OrderCard extends StatelessWidget {
  const OrderCard(this.order, {super.key});

  final WorkOrder order;

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        onTap: () => context.push<void>(OrderPage(id: order.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '#${order.id} · ${fleet.vehicleName(order.vehicleId)}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
                Pill(
                  order.status.label,
                  color: context.tone(order.status.color),
                ),
              ],
            ),
            Text(
              order.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleMedium,
            ),
            Row(
              spacing: 8,
              children: [
                Text(money(order.total), style: context.text.labelLarge),
                Expanded(
                  child: Text(
                    order.doneAt != null
                        ? 'done ${Fmt.dayMonth(order.doneAt!)}'
                        : order.dueOn != null
                        ? 'planned ${Fmt.dayMonth(order.dueOn!)}'
                        : 'opened ${Fmt.ago(order.createdAt)}',
                    style: context.text.bodySmall,
                  ),
                ),
                if (order.needsApproval(fleet.prefs.approvalCents))
                  Pill(
                    'Needs approval',
                    color: context.tone(const Color(0xFF0284C7)),
                  )
                else if (order.grounds && order.isOpen)
                  Pill('Off the road', color: context.colors.error),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

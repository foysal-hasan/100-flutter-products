import 'package:parcelo/core/core.dart';

import '../../domain/shipment.dart';
import '../pages/shipment_page.dart';
import 'common.dart';
import 'route_strip.dart';

class ShipmentCard extends StatelessWidget {
  const ShipmentCard({super.key, required this.shipment});

  final Shipment shipment;

  static String dueLabel(Shipment s, DateTime now) {
    if (s.isFinished) return Fmt.weekday(s.finishedAt!);
    if (s.collectBy case final deadline?) {
      return 'Until ${Fmt.weekday(deadline)}';
    }
    final days = s.eta.dateOnly.difference(now.dateOnly).inDays;
    if (days < 0) return days == -1 ? '1 day late' : '${-days} days late';
    if (days == 0) return 'By ${Fmt.time(s.eta)} today';
    return days == 1 ? 'Tomorrow' : Fmt.weekday(s.eta);
  }

  @override
  Widget build(BuildContext context) {
    final tone = statusColor(context, shipment);
    final muted = context.colors.onSurfaceVariant;
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(ShipmentPage(shipmentId: shipment.id)),
      child: Column(
        children: [
          Row(
            children: [
              CarrierMark(shipment.carrier),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shipment.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    Text(
                      '${shipment.isOutgoing ? 'To' : 'From'} '
                      '${shipment.party}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
              if (shipment.isOutgoing)
                Icon(Icons.north_east_rounded, size: 18, color: muted),
            ],
          ),
          const SizedBox(height: 12),
          RouteStrip(progress: shipment.status.progress, color: tone),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  shipment.status.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall?.copyWith(color: tone),
                ),
              ),
              Text(
                dueLabel(shipment, DateTime.now()),
                style: context.text.bodyMedium?.copyWith(color: muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One-line parcel row for dense lists.
class ShipmentTile extends StatelessWidget {
  const ShipmentTile({super.key, required this.shipment});

  final Shipment shipment;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
    leading: CarrierMark(shipment.carrier),
    title: Text(shipment.title, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: Text(
      '${shipment.isOutgoing ? 'To' : 'From'} ${shipment.party}',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    trailing: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          ShipmentCard.dueLabel(shipment, DateTime.now()),
          style: context.text.labelLarge,
        ),
        Text(
          shipment.status.label,
          style: context.text.labelSmall?.copyWith(
            color: statusColor(context, shipment),
          ),
        ),
      ],
    ),
    onTap: () => context.push<void>(ShipmentPage(shipmentId: shipment.id)),
  );
}

/// Bordered list of [ShipmentTile]s.
class ShipmentList extends StatelessWidget {
  const ShipmentList({super.key, required this.shipments});

  final List<Shipment> shipments;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (i, shipment) in shipments.indexed) ...[
          if (i > 0) const Divider(indent: 66),
          ShipmentTile(shipment: shipment),
        ],
      ],
    ),
  );
}

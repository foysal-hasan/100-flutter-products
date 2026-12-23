import 'package:parcelo/core/core.dart';

import '../../domain/shipment.dart';
import '../../domain/town.dart';
import '../widgets/common.dart';
import '../widgets/parcel_details.dart';
import '../widgets/route_map.dart';
import '../widgets/shipment_card.dart';
import '../widgets/timeline.dart';
import 'add_parcel_page.dart';
import 'drop_off_page.dart';
import 'label_page.dart';
import 'pickup_page.dart';

class ShipmentPage extends StatelessWidget {
  const ShipmentPage({super.key, required this.shipmentId});

  final String shipmentId;

  void _archive(BuildContext context, Shipment shipment) {
    context.read<CollectionCubit<Shipment>>().update(
      shipment.copyWith(isArchived: !shipment.isArchived),
    );
    context.toast(shipment.isArchived ? 'Back in your list' : 'Archived');
  }

  @override
  Widget build(BuildContext context) {
    final shipment = context.select(
      (CollectionCubit<Shipment> c) =>
          c.state.items.where((s) => s.id == shipmentId).firstOrNull,
    );
    if (shipment == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'This parcel was deleted',
        ),
      );
    }
    final tone = statusColor(context, shipment);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit parcel',
            onPressed: () =>
                context.push<void>(AddParcelPage(shipment: shipment)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: shipment.isArchived ? 'Restore' : 'Archive',
            onPressed: () => _archive(context, shipment),
            icon: Icon(
              shipment.isArchived
                  ? Icons.unarchive_outlined
                  : Icons.archive_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Delete parcel',
            onPressed: () => context
              ..removeWithUndo<Shipment>(shipment, '${shipment.title} deleted')
              ..pop<void>(),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          Text(shipment.title, style: context.text.headlineMedium),
          const SizedBox(height: 2),
          Text(
            '${shipment.status.label}, '
            '${ShipmentCard.dueLabel(shipment, DateTime.now()).toLowerCase()}',
            style: context.text.titleMedium?.copyWith(color: tone),
          ),
          const SizedBox(height: 14),
          RouteMap(
            from: townNamed(shipment.origin),
            to: townNamed(shipment.destination),
            progress: shipment.status.progress,
            color: Color(shipment.carrier.colorValue),
          ),
          const SizedBox(height: 12),
          _Actions(shipment: shipment),
          CodeCard(shipment: shipment),
          const SizedBox(height: 12),
          ParcelDetails(shipment: shipment),
          const SectionHeader('Timeline'),
          Timeline(events: shipment.events, color: tone),
          ClaimSection(shipment: shipment),
        ],
      ),
      bottomNavigationBar: shipment.isFinished
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: OutlinedButton.icon(
                onPressed: () => context
                    .read<CollectionCubit<Shipment>>()
                    .update(shipment.advance(DateTime.now())),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Check for update'),
              ),
            ),
    );
  }
}

/// What the user can do in the current state.
class _Actions extends StatelessWidget {
  const _Actions({required this.shipment});

  final Shipment shipment;

  @override
  Widget build(BuildContext context) {
    final action = switch (shipment) {
      _
          when shipment.status == ShipmentStatus.atPickup &&
              !shipment.isOutgoing =>
        (
          Icons.qr_code_scanner_rounded,
          'Collect it at ${shipment.dropOffNote}',
          'Show the pickup code by ${Fmt.weekday(shipment.collectBy!)}',
          PickupPage(shipment: shipment) as Widget,
        ),
      _ when shipment.status == ShipmentStatus.attempted => (
        Icons.doorbell_outlined,
        'Nobody was home',
        'Choose a safe place, a pickup point or another try',
        DropOffPage(shipment: shipment),
      ),
      _ when shipment.canChangeDropOff => (
        Icons.where_to_vote_outlined,
        shipment.dropOff.label,
        shipment.dropOffNote.isEmpty
            ? 'Tap to choose another place'
            : shipment.dropOffNote,
        DropOffPage(shipment: shipment),
      ),
      _ when shipment.isOutgoing && !shipment.isFinished => (
        Icons.sticky_note_2_outlined,
        'Shipping label',
        'Show it at the counter or print it',
        LabelPage(shipmentId: shipment.id),
      ),
      _ => null,
    };
    if (action == null) return const SizedBox.shrink();
    final (icon, title, subtitle, page) = action;
    final isUrgent = shipment.status.needsAction;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        color: isUrgent ? context.colors.primary : null,
        onTap: () => context.push<void>(page),
        child: Row(
          children: [
            Icon(
              icon,
              color: isUrgent
                  ? context.colors.onPrimary
                  : context.colors.primary,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: isUrgent ? context.colors.onPrimary : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.text.titleMedium?.copyWith(
                        color: isUrgent ? context.colors.onPrimary : null,
                      ),
                    ),
                    Text(subtitle),
                  ],
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isUrgent ? context.colors.onPrimary : null,
            ),
          ],
        ),
      ),
    );
  }
}

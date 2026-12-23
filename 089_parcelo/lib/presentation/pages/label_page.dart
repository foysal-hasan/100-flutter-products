import 'package:flutter/services.dart';
import 'package:parcelo/core/core.dart';

import '../../domain/address.dart';
import '../../domain/shipment.dart';
import '../widgets/barcode.dart';
import '../widgets/common.dart';

/// Shipping label of an outgoing parcel.
class LabelPage extends StatelessWidget {
  const LabelPage({super.key, required this.shipmentId});

  final String shipmentId;

  @override
  Widget build(BuildContext context) {
    final shipment = context.select(
      (CollectionCubit<Shipment> c) =>
          c.state.items.where((s) => s.id == shipmentId).firstOrNull,
    );
    final addresses = context.watch<CollectionCubit<Address>>().items;
    if (shipment == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.sticky_note_2_outlined,
          title: 'This label was deleted',
        ),
      );
    }
    final from = addresses.where((a) => a.isHome).firstOrNull;
    final to = addresses.where((a) => a.name == shipment.party).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shipping label'),
        actions: [
          IconButton(
            tooltip: 'Copy tracking code',
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: shipment.code));
              if (context.mounted) context.toast('Tracking code copied');
            },
            icon: const Icon(Icons.copy_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _Label(shipment: shipment, from: from, to: to),
          const SizedBox(height: 16),
          Text(
            'Hand it in at any ${shipment.carrier.label} counter. They scan '
            'this screen and print the sticker for you.',
            style: context.text.bodyLarge,
          ),
          const SizedBox(height: 6),
          Text(
            shipment.carrier.hours,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.shipment, required this.from, required this.to});

  final Shipment shipment;
  final Address? from;
  final Address? to;

  @override
  Widget build(BuildContext context) {
    const ink = Colors.black;
    final small = context.text.bodySmall?.copyWith(color: ink);
    Widget rule() => Container(height: 2, color: ink);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: Color(shipment.carrier.colorValue),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CarrierMark(shipment.carrier, size: 34),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    shipment.carrier.label,
                    style: context.text.titleLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                Text(
                  'by ${Fmt.dayMonth(shipment.eta)}',
                  style: context.text.titleSmall?.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              'From: ${from == null ? shipment.origin : '${from!.name}, ${from!.street}, ${from!.postcode} ${from!.town}'}',
              style: small,
            ),
          ),
          rule(),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('To', style: small),
                Text(
                  shipment.party,
                  style: context.text.headlineSmall?.copyWith(color: ink),
                ),
                if (to != null)
                  Text(
                    '${to!.street}\n${to!.postcode}',
                    style: context.text.titleMedium?.copyWith(color: ink),
                  ),
                Text(
                  shipment.destination.toUpperCase(),
                  style: context.text.titleLarge?.copyWith(color: ink),
                ),
              ],
            ),
          ),
          rule(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
            child: Barcode(shipment.code, height: 92),
          ),
        ],
      ),
    );
  }
}

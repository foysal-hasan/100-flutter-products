import 'package:flutter/services.dart';
import 'package:parcelo/core/core.dart';

import '../../domain/carrier.dart';
import '../../domain/shipment.dart';
import '../../domain/stats.dart';
import '../widgets/common.dart';
import '../widgets/shipment_card.dart';

/// One carrier: how to reach it and every parcel it handled.
class CarrierPage extends StatelessWidget {
  const CarrierPage({super.key, required this.carrier});

  final Carrier carrier;

  @override
  Widget build(BuildContext context) {
    final parcels =
        context
            .watch<CollectionCubit<Shipment>>()
            .items
            .where((s) => s.carrier == carrier)
            .toList()
          ..sort((a, b) => b.eta.compareTo(a.eta));
    final stats = DeliveryStats(parcels);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            children: [
              CarrierMark(carrier, size: 56),
              const SizedBox(width: 16),
              Expanded(
                child: Text(carrier.label, style: context.text.headlineMedium),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FactCard(
            children: [
              if (stats.delivered.isNotEmpty) ...[
                FactRow('On time', Fmt.percent(stats.onTimeRate)),
                FactRow(
                  'Average journey',
                  '${stats.averageDays.toStringAsFixed(1)} days',
                ),
              ],
              FactRow('Parcels with you', '${parcels.length}'),
              if (carrier.hours.isNotEmpty) FactRow('Service', carrier.hours),
            ],
          ),
          if (carrier.phone.isNotEmpty) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: carrier.phone));
                if (context.mounted) context.toast('Number copied');
              },
              icon: const Icon(Icons.phone_outlined),
              label: Text('Copy ${carrier.phone}'),
            ),
          ],
          if (parcels.isNotEmpty) ...[
            const SectionHeader('Parcels'),
            ShipmentList(shipments: parcels),
          ],
        ],
      ),
    );
  }
}

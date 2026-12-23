import 'package:parcelo/core/core.dart';

import '../../data/catalog.dart';
import '../../domain/shipment.dart';
import '../widgets/barcode.dart';
import '../widgets/common.dart';

/// Pickup code to show at the counter.
class PickupPage extends StatelessWidget {
  const PickupPage({super.key, required this.shipment});

  final Shipment shipment;

  /// Six digits derived from the tracking code.
  String get _pin =>
      (shipment.code.codeUnits.fold(7, (hash, c) => hash * 31 + c) % 1000000)
          .abs()
          .toString()
          .padLeft(6, '0');

  void _collect(BuildContext context) {
    context.read<CollectionCubit<Shipment>>().update(
      shipment.advance(DateTime.now()),
    );
    context
      ..pop<void>()
      ..toast('${shipment.title} collected');
  }

  @override
  Widget build(BuildContext context) {
    final point = pickupPoints
        .where((p) => p.name == shipment.dropOffNote)
        .firstOrNull;
    final left = shipment.collectBy!.difference(DateTime.now().dateOnly).inDays;
    return Scaffold(
      appBar: AppBar(title: const Text('Collect')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.colors.outlineVariant),
            ),
            child: Column(
              children: [
                Text(
                  shipment.title,
                  textAlign: TextAlign.center,
                  style: context.text.titleLarge?.copyWith(color: Colors.black),
                ),
                const SizedBox(height: 18),
                Barcode(shipment.code, height: 110),
                const SizedBox(height: 22),
                Text(
                  'Pickup PIN',
                  style: context.text.bodyMedium?.copyWith(
                    color: const Color(0xFF55524C),
                  ),
                ),
                Text(
                  '${_pin.substring(0, 3)} ${_pin.substring(3)}',
                  style: context.text.displaySmall?.copyWith(
                    color: Colors.black,
                    letterSpacing: 4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          FactCard(
            children: [
              FactRow('Where', shipment.dropOffNote),
              if (point != null) FactRow('Address', point.street),
              if (point != null) FactRow('Open', point.hours),
              FactRow(
                'Collect by',
                '${Fmt.weekday(shipment.collectBy!)}, '
                    '${left <= 0
                        ? 'last day'
                        : left == 1
                        ? '1 day left'
                        : '$left days left'}',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Bring an ID. After the last day it goes back to '
            '${shipment.party}.',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        child: FilledButton(
          onPressed: () => _collect(context),
          child: const Text('I have it'),
        ),
      ),
    );
  }
}

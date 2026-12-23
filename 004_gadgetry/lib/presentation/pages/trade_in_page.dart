import 'package:gadgetry/core/core.dart';

import '../../domain/trade_in.dart';
import '../widgets/device_art.dart';
import '../widgets/store_widgets.dart';
import 'order_detail_page.dart';
import 'trade_in_form_page.dart';

/// Offers the customer collected, ready ones first.
class TradeInPage extends StatelessWidget {
  const TradeInPage({super.key});

  Future<void> _delete(BuildContext context, TradeIn offer) async {
    final offers = context.read<CollectionCubit<TradeIn>>();
    final messenger = ScaffoldMessenger.of(context);
    if (!await offers.remove(offer.id)) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Offer deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => offers.add(offer),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final offers = [...context.watch<CollectionCubit<TradeIn>>().items]
      ..sort((a, b) => a.statusAt(now).index.compareTo(b.statusAt(now).index));
    return Scaffold(
      appBar: AppBar(title: const Text('Trade-in')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            'Answer four questions, get a price, take it off your next order. '
            'Send the old device in the box of the new one.',
            style: context.text.bodyLarge,
          ),
          const SizedBox(height: Gap.xl),
          for (final offer in offers)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _OfferTile(offer, onDelete: () => _delete(context, offer)),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: () => context.push<void>(const TradeInFormPage()),
          child: const Text('Get an offer'),
        ),
      ),
    );
  }
}

class _OfferTile extends StatelessWidget {
  const _OfferTile(this.offer, {required this.onDelete});

  final TradeIn offer;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final status = offer.statusAt(DateTime.now());
    final isReady = status == TradeInStatus.ready;
    return Opacity(
      opacity: status == TradeInStatus.expired ? 0.6 : 1,
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
        onTap: offer.orderId == null
            ? null
            : () =>
                  context.push<void>(OrderDetailPage(orderId: offer.orderId!)),
        child: Row(
          spacing: Gap.md,
          children: [
            SizedBox.square(
              dimension: 60,
              child: DeviceStage(
                kind: offer.kind,
                color: const Color(0xFF6B7690),
                padding: 6,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(offer.name, style: context.text.titleSmall),
                  Text(
                    switch (status) {
                      TradeInStatus.ready =>
                        '${offer.condition.label}, valid until '
                            '${Fmt.dayMonth(offer.validUntil)}',
                      TradeInStatus.applied => 'Used on ${offer.orderId}',
                      TradeInStatus.expired =>
                        'Expired ${Fmt.dayMonth(offer.validUntil)}',
                    },
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              Fmt.money(offer.value, decimals: 0),
              style: context.text.titleLarge?.copyWith(
                color: isReady ? goodColor(context) : null,
              ),
            ),
            if (status == TradeInStatus.applied)
              const SizedBox(width: 8)
            else
              IconButton(
                tooltip: 'Delete offer',
                onPressed: onDelete,
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
          ],
        ),
      ),
    );
  }
}

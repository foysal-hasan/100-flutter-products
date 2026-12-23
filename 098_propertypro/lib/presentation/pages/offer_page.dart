import 'package:propertypro/core/core.dart';

import '../../domain/offer.dart';
import '../../domain/property.dart';
import '../market_scope.dart';
import '../widgets/home_card.dart';
import '../widgets/money_widgets.dart';
import '../widgets/offer_actions.dart';
import '../widgets/tone.dart';

/// One offer with its terms, negotiation and next steps.
class OfferPage extends StatelessWidget {
  const OfferPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final offer = market.offers.where((o) => o.id == id).firstOrNull;
    final home = offer == null ? null : market.home(offer.propertyId);
    if (offer == null || home == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.handshake_outlined,
          title: 'Offer not found',
        ),
      );
    }
    final now = DateTime.now();
    final status = offer.statusAt(now);
    final countered = status == OfferStatus.countered;
    final left = offer.expiresAt.difference(now);
    return Scaffold(
      appBar: AppBar(title: const Text('Offer')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Pill(status.label, color: context.tone(status.color)),
                    const Spacer(),
                    if (offer.isLive(now))
                      Text(
                        '${left.inHours}h ${left.inMinutes % 60}m to answer',
                        style: context.text.bodySmall,
                      ),
                  ],
                ),
                const SizedBox(height: Gap.md),
                Row(
                  children: [
                    Expanded(
                      child: _Figure(
                        offer.isMine ? 'Your offer' : offer.buyer,
                        offer.amount,
                        faded: countered,
                      ),
                    ),
                    if (countered)
                      Expanded(child: _Figure('Seller asks', offer.counter))
                    else
                      Expanded(child: _Figure('Asking', home.price)),
                  ],
                ),
                const SizedBox(height: Gap.sm),
                Text(
                  '${Fmt.percent(offer.amount / home.price, decimals: 1)} of '
                  'the asking price',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.md),
          OfferActions(offer, home),
          HomeRow(home),
          const SectionHeader('Terms'),
          AppCard(
            child: Column(
              children: [
                AmountRow(
                  'Deposit',
                  '${offer.depositPercent}% · '
                      '${dollars(offer.amount * offer.depositPercent / 100)}',
                ),
                AmountRow('Move in', 'after ${offer.closeDays} days'),
                AmountRow('Conditions', offer.conditions.isEmpty ? 'None' : ''),
                for (final c in offer.conditions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      spacing: Gap.sm,
                      children: [
                        Icon(
                          Icons.rule_rounded,
                          size: 18,
                          color: context.colors.primary,
                        ),
                        Text(c.label),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (offer.message.isNotEmpty) ...[
            const SectionHeader('Message'),
            Text('"${offer.message}"', style: context.text.bodyLarge),
          ],
          const SectionHeader('Negotiation'),
          EventLog(offer.events, myName: market.myName),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.value, {this.faded = false});

  final String label;
  final int value;
  final bool faded;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.bodySmall,
      ),
      FittedBox(
        child: Text(
          dollars(value),
          style: context.text.headlineSmall?.copyWith(
            color: faded ? context.colors.onSurfaceVariant : null,
          ),
        ),
      ),
    ],
  );
}

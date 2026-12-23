import 'package:propertypro/core/core.dart';

import '../../domain/offer.dart';
import '../../domain/property.dart';
import '../../domain/viewing.dart';
import '../market_scope.dart';
import '../pages/offer_page.dart';
import '../pages/viewing_page.dart';
import 'house_art.dart';
import 'tone.dart';

class ViewingCard extends StatelessWidget {
  const ViewingCard(this.viewing, {super.key});

  final Viewing viewing;

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final past = !viewing.at.isAfter(DateTime.now());
    final status = past && viewing.status == ViewingStatus.confirmed
        ? viewing.stars > 0
              ? 'Rated ${viewing.stars} of 5'
              : 'Done'
        : viewing.status.label;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        onTap: () => context.push<void>(ViewingPage(id: viewing.id)),
        child: Row(
          spacing: Gap.lg,
          children: [
            Container(
              width: 54,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: context.colors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    Fmt.pattern('MMM', viewing.at).toUpperCase(),
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                  Text(
                    '${viewing.at.day}',
                    style: context.text.titleLarge?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    market.title(viewing.propertyId),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  Text(
                    '${Fmt.time(viewing.at)} · '
                    '${market.prefs.isAgency ? (viewing.isMine ? market.myName : viewing.visitor) : market.agent(viewing.agentId)?.name ?? 'Agency'}'
                    '${viewing.isVideo ? ' · video' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall,
                  ),
                  Pill(status, color: context.tone(viewing.status.color)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}

class OfferCard extends StatelessWidget {
  const OfferCard(this.offer, {super.key});

  final Offer offer;

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final home = market.home(offer.propertyId);
    final now = DateTime.now();
    final status = offer.statusAt(now);
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        onTap: () => context.push<void>(OfferPage(id: offer.id)),
        child: Row(
          spacing: 14,
          children: [
            if (home != null)
              SizedBox(
                width: 74,
                height: 74,
                child: HouseArt(home, radius: 12),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(dollars(offer.amount), style: context.text.titleLarge),
                  Text(
                    market.prefs.isAgency
                        ? '${offer.isMine ? market.myName : offer.buyer} · '
                              '${market.title(offer.propertyId)}'
                        : market.title(offer.propertyId),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium,
                  ),
                  Row(
                    spacing: Gap.sm,
                    children: [
                      Flexible(
                        child: Pill(
                          status.label,
                          color: context.tone(status.color),
                        ),
                      ),
                      if (offer.isLive(now))
                        Text(
                          '${offer.expiresAt.difference(now).inHours}h left',
                          style: context.text.bodySmall,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

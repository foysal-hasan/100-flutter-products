import 'package:propertypro/core/core.dart';

import '../../domain/market.dart';
import '../../domain/offer.dart';
import '../../domain/property.dart';
import '../../domain/viewing.dart';
import '../market_scope.dart';
import '../widgets/activity_cards.dart';
import '../widgets/home_card.dart';
import 'property_settings.dart';

/// What the agency has to do today.
class AgencyOverviewPage extends StatelessWidget {
  const AgencyOverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final now = DateTime.now();
    final active = market.homes.where((h) => h.isActive).toList();
    final waiting = market.offers
        .where((o) => o.statusAt(now) == OfferStatus.sent)
        .toList();
    final requests =
        market.viewings
            .where(
              (v) => v.status == ViewingStatus.requested && v.at.isAfter(now),
            )
            .toList()
          ..sort((a, b) => a.at.compareTo(b.at));
    final stale = active.where((h) => h.daysListed(now) >= 45).toList()
      ..sort((a, b) => b.daysListed(now).compareTo(a.daysListed(now)));
    final stats = areaStats(market.homes);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agency desk'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const PropertySettings()),
            icon: Avatar(market.myName, size: 30),
          ),
          const SizedBox(width: Gap.xs),
        ],
      ),
      body: CollectionView<Property>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Row(
              spacing: Gap.sm,
              children: [
                Expanded(
                  child: StatTile(label: 'For sale', value: '${active.length}'),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Open offers',
                    value: '${waiting.length}',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Requests',
                    value: '${requests.length}',
                  ),
                ),
              ],
            ),
            SectionHeader(
              'Offers to answer',
              actionLabel: 'All offers',
              onAction: () => AppShell.goTo(context, 2),
            ),
            if (waiting.isEmpty) const Text('Every offer has an answer.'),
            for (final o in waiting.take(3)) OfferCard(o),
            SectionHeader(
              'Viewing requests',
              actionLabel: 'Calendar',
              onAction: () => AppShell.goTo(context, 3),
            ),
            if (requests.isEmpty) const Text('No open requests.'),
            for (final v in requests.take(3)) ViewingCard(v),
            if (stale.isNotEmpty) ...[
              const SectionHeader('Slow to sell'),
              for (final h in stale)
                HomeRow(
                  h,
                  subtitle:
                      '${h.daysListed(now)} days · ${h.views} views · '
                      '${h.lastDrop > 0 ? 'reduced' : 'never reduced'}',
                ),
            ],
            const SectionHeader('Median asking price by area'),
            AppCard(
              child: Column(
                spacing: Gap.md,
                children: [
                  for (final s in stats)
                    Row(
                      spacing: Gap.md,
                      children: [
                        SizedBox(
                          width: 96,
                          child: Text(s.area, style: context.text.bodyMedium),
                        ),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: s.medianPrice / stats.first.medianPrice,
                            minHeight: 10,
                            borderRadius: BorderRadius.circular(5),
                            backgroundColor: context.colors.primary.withValues(
                              alpha: 0.10,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 54,
                          child: Text(
                            shortPrice(s.medianPrice),
                            textAlign: TextAlign.end,
                            style: context.text.titleSmall,
                          ),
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

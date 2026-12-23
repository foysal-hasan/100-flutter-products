import 'package:propertypro/core/core.dart';

import '../../domain/offer.dart';
import '../../domain/viewing.dart';
import '../market_scope.dart';
import '../widgets/activity_cards.dart';

/// The buyer's viewings and offers.
class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final now = DateTime.now();
    final viewings = market.viewings.where((v) => v.isMine).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    final upcoming = viewings.where((v) => v.isUpcoming(now)).toList();
    final past = viewings.where((v) => !v.isUpcoming(now)).toList().reversed;
    final offers = market.offers.where((o) => o.isMine).toList()
      ..sort((a, b) => b.events.last.at.compareTo(a.events.last.at));
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Activity'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Viewings'),
              Tab(text: 'Offers'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            CollectionView<Viewing>(
              builder: (context, _) => viewings.isEmpty
                  ? EmptyState(
                      icon: Icons.event_outlined,
                      title: 'No viewings yet',
                      message: 'Open a home and book a time.',
                      actionLabel: 'Browse homes',
                      onAction: () => AppShell.goTo(context, 0),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      children: [
                        for (final v in upcoming) ViewingCard(v),
                        if (past.isNotEmpty) ...[
                          const SectionHeader('Past'),
                          for (final v in past) ViewingCard(v),
                        ],
                      ],
                    ),
            ),
            CollectionView<Offer>(
              builder: (context, _) => offers.isEmpty
                  ? const EmptyState(
                      icon: Icons.handshake_outlined,
                      title: 'No offers yet',
                      message: 'Your offers and answers appear here.',
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [for (final o in offers) OfferCard(o)],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

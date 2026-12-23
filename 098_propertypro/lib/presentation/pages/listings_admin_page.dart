import 'package:propertypro/core/core.dart';

import '../../domain/offer.dart';
import '../../domain/property.dart';
import '../../domain/viewing.dart';
import '../market_scope.dart';
import '../widgets/activity_cards.dart';
import '../widgets/home_card.dart';
import '../widgets/tone.dart';
import 'listing_form_page.dart';

class ListingsAdminPage extends StatefulWidget {
  const ListingsAdminPage({super.key});

  @override
  State<ListingsAdminPage> createState() => _ListingsAdminPageState();
}

class _ListingsAdminPageState extends State<ListingsAdminPage> {
  final _search = TextEditingController();
  ListingStatus? _status;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final now = DateTime.now();
    final query = _search.text.trim().toLowerCase();
    final homes = market.homes
        .where(
          (h) =>
              (_status == null || h.status == _status) &&
              '${h.title} ${h.area}'.toLowerCase().contains(query),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Listings')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_listing',
        onPressed: () => context.push<void>(const ListingFormPage()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Listing'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SearchField(
              controller: _search,
              hint: 'Street or area',
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: Gap.md),
          ChoiceChips<ListingStatus?>(
            values: const [null, ...ListingStatus.values],
            selected: _status,
            labelOf: (s) =>
                '${s?.label ?? 'All'} '
                '${market.homes.where((h) => s == null || h.status == s).length}',
            padding: const EdgeInsets.symmetric(horizontal: 16),
            onSelected: (s) => setState(() => _status = s),
          ),
          Expanded(
            child: homes.isEmpty
                ? EmptyState(
                    icon: Icons.home_work_outlined,
                    title: 'No listings here',
                    actionLabel: 'Clear filters',
                    onAction: () => setState(() {
                      _search.clear();
                      _status = null;
                    }),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: homes.length,
                    itemBuilder: (_, i) => HomeRow(
                      homes[i],
                      subtitle:
                          '${homes[i].daysListed(now)} days · '
                          '${homes[i].views} views',
                      trailing: Pill(
                        homes[i].status.label,
                        color: context.tone(homes[i].status.color),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// All offers, those waiting for an answer first.
class AgencyOffersPage extends StatelessWidget {
  const AgencyOffersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final now = DateTime.now();
    final offers = [...market.offers]
      ..sort((a, b) => b.amount.compareTo(a.amount));
    final byHome = <String, List<Offer>>{};
    for (final o in offers) {
      (byHome[o.propertyId] ??= []).add(o);
    }
    final ids = byHome.keys.toList()
      ..sort((a, b) {
        int live(String id) => byHome[id]!.where((o) => o.isLive(now)).length;
        return live(b).compareTo(live(a));
      });
    return Scaffold(
      appBar: AppBar(title: const Text('Offers')),
      body: ids.isEmpty
          ? const EmptyState(
              icon: Icons.handshake_outlined,
              title: 'No offers yet',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                for (final id in ids) ...[
                  SectionHeader(
                    market.title(id),
                    actionLabel: market.home(id) == null
                        ? null
                        : 'asks ${shortPrice(market.home(id)!.price)}',
                    padding: const EdgeInsets.only(top: 12, bottom: 10),
                  ),
                  for (final o in byHome[id]!) OfferCard(o),
                ],
              ],
            ),
    );
  }
}

/// Every upcoming viewing grouped by day.
class AgencyViewingsPage extends StatelessWidget {
  const AgencyViewingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final viewings =
        Market.watch(context).viewings.where((v) => v.isUpcoming(now)).toList()
          ..sort((a, b) => a.at.compareTo(b.at));
    final days = {for (final Viewing v in viewings) v.at.dateOnly};
    return Scaffold(
      appBar: AppBar(title: const Text('Viewings')),
      body: viewings.isEmpty
          ? const EmptyState(
              icon: Icons.event_outlined,
              title: 'No viewings planned',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                for (final day in days) ...[
                  SectionHeader(
                    Fmt.weekday(day),
                    padding: const EdgeInsets.only(top: 12, bottom: 10),
                  ),
                  for (final v in viewings)
                    if (v.at.isSameDay(day)) ViewingCard(v),
                ],
              ],
            ),
    );
  }
}

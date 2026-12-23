import 'package:propertypro/core/core.dart';

import '../../domain/market.dart';
import '../../domain/offer.dart';
import '../../domain/property.dart';
import '../market_scope.dart';
import '../widgets/floor_plan.dart';
import '../widgets/home_card.dart';
import '../widgets/home_sections.dart';
import '../widgets/house_art.dart';
import '../widgets/money_widgets.dart';
import '../widgets/tone.dart';
import 'agent_page.dart';
import 'listing_form_page.dart';
import 'offer_form_page.dart';
import 'offer_page.dart';
import 'viewing_form_page.dart';

/// Everything about one home.
class HomeDetailPage extends StatelessWidget {
  const HomeDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final home = market.home(id);
    if (home == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Listing removed',
          message: 'The agency took this home offline.',
        ),
      );
    }
    final now = DateTime.now();
    final agent = market.agent(home.agentId);
    final estimate = estimateValue(home, market.homes);
    final saved = market.savedHome(id);
    final comparing = market.prefs.compare.contains(id);
    final agency = market.prefs.isAgency;
    return Scaffold(
      bottomNavigationBar: agency ? null : _Actions(home, market),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 280,
            actions: [
              if (agency)
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF1F2937),
                  ),
                  tooltip: 'Edit listing',
                  onPressed: () =>
                      context.push<void>(ListingFormPage(home: home)),
                  icon: const Icon(Icons.edit_outlined),
                )
              else ...[
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: comparing
                        ? context.colors.tertiary
                        : Colors.white,
                    foregroundColor: const Color(0xFF1F2937),
                  ),
                  tooltip: comparing ? 'Stop comparing' : 'Compare',
                  onPressed: () => context.toggleCompare(id),
                  icon: const Icon(Icons.compare_arrows_rounded),
                ),
                SaveButton(home),
              ],
              const SizedBox(width: Gap.xs),
            ],
            leading: IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF1F2937),
              ),
              tooltip: 'Back',
              onPressed: () => context.pop<void>(),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            flexibleSpace: FlexibleSpaceBar(background: _Gallery(home)),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            sliver: SliverList.list(
              children: [
                Row(
                  spacing: Gap.sm,
                  children: [
                    Pill(
                      home.status.label,
                      color: context.tone(home.status.color),
                    ),
                    if (home.lastDrop > 0)
                      Pill(
                        'Reduced by ${dollars(home.lastDrop)}',
                        icon: Icons.trending_down_rounded,
                        color: context.tone(const Color(0xFF15803D)),
                      ),
                  ],
                ),
                const SizedBox(height: Gap.sm),
                Text(dollars(home.price), style: context.text.headlineLarge),
                Text(
                  '${home.title}, ${home.area}',
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: Gap.lg),
                FactGrid(home),
                const SizedBox(height: Gap.lg),
                Text(home.description, style: context.text.bodyLarge),
                const SizedBox(height: Gap.md),
                Wrap(
                  spacing: Gap.sm,
                  runSpacing: Gap.sm,
                  children: [
                    for (final f in home.features)
                      Pill(f, icon: Icons.check_rounded),
                  ],
                ),
                if (saved != null) NoteCard(saved),
                const SectionHeader('Floor plan'),
                FloorPlan(home, sizeLabel: market.size),
                if (estimate != null) ...[
                  const SectionHeader('Is the price fair?'),
                  EstimateCard(home, estimate),
                ],
                if (home.prices.length > 1) ...[
                  const SectionHeader('Price history'),
                  PriceHistory(home),
                ],
                if (!agency) ...[
                  const SectionHeader('What it costs you'),
                  MonthlyCostCard(
                    market.costOf(home.price, fee: home.monthlyFee),
                  ),
                  const SizedBox(height: Gap.sm),
                  Text(
                    'With ${dollars(market.prefs.profile.savings)} down at '
                    '${market.prefs.profile.rate}% over '
                    '${market.prefs.profile.years} years. Change this in '
                    'Budget.',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
                const SectionHeader('Listed by'),
                if (agent != null)
                  Card(
                    child: ListTile(
                      leading: Avatar(agent.name),
                      title: Text(agent.name),
                      subtitle: Text(
                        '${home.daysListed(now)} days on the market · '
                        '${home.views} views',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => context.push<void>(AgentPage(id: agent.id)),
                    ),
                  ),
                if (agency) ...[
                  const SectionHeader('Audit trail'),
                  EventLog(home.events),
                ] else if (estimate != null) ...[
                  const SectionHeader('Similar homes'),
                  for (final p in estimate.comparables.take(3)) HomeRow(p),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions(this.home, this.market);

  final Property home;
  final Market market;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final problem = offerProblem(home, market.offers, now);
    final mine = market.offers
        .where(
          (o) =>
              o.isMine &&
              o.propertyId == home.id &&
              (o.isLive(now) || o.savedStatus == OfferStatus.accepted),
        )
        .firstOrNull;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Row(
          spacing: Gap.md,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: home.isActive
                    ? () => context.push<void>(ViewingFormPage(home: home))
                    : null,
                child: const Text('Book viewing'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: mine != null
                    ? () => context.push<void>(OfferPage(id: mine.id))
                    : problem == null
                    ? () => context.push<void>(OfferFormPage(home: home))
                    : null,
                child: Text(
                  mine != null
                      ? 'Your offer'
                      : problem == null
                      ? 'Make an offer'
                      : home.status.label,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery(this.home);

  final Property home;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      PageView(
        onPageChanged: (i) => setState(() => _index = i),
        children: [
          for (var i = 0; i < HouseArt.scenes.length; i++)
            HouseArt(widget.home, scene: i),
        ],
      ),
      Positioned(
        right: 12,
        bottom: 12,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            '${HouseArt.scenes[_index]} · ${_index + 1}/'
            '${HouseArt.scenes.length}',
            style: context.text.labelMedium?.copyWith(color: Colors.white),
          ),
        ),
      ),
    ],
  );
}

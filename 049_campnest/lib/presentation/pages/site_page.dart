import 'package:campnest/core/core.dart';

import '../../domain/site.dart';
import '../../domain/stay.dart';
import '../camp_desk.dart';
import '../widgets/bits.dart';
import '../widgets/camp_scene.dart';
import '../widgets/site_card.dart';
import 'book_page.dart';

class SitePage extends StatelessWidget {
  const SitePage({super.key, required this.siteId, this.dates});

  final String siteId;
  final StayDates? dates;

  @override
  Widget build(BuildContext context) {
    final site = context.watch<CollectionCubit<Campsite>>().byId(siteId);
    if (site == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.holiday_village_outlined,
          title: 'Campsite not found',
        ),
      );
    }
    final open = site.isOpen(DateTime.now());
    return Scaffold(
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${cents(site.priceCents)} a night',
                      style: context.text.titleLarge,
                    ),
                    Text(
                      'tent pitch, two guests',
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: () => context.push<void>(
                  BookPage(site: site, initialDates: dates),
                ),
                child: const Text('Choose a plot'),
              ),
            ],
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: context.colors.surface,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: IconButton(
                tooltip: 'Back',
                style: IconButton.styleFrom(
                  backgroundColor: context.colors.surfaceContainerLowest,
                ),
                onPressed: () => context.pop<void>(),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            actions: [HeartButton(site), const SizedBox(width: 10)],
            flexibleSpace: FlexibleSpaceBar(
              background: CampScene(
                region: site.region,
                seed: site.id.hashCode % 97,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            sliver: SliverList.list(
              children: [
                Text(site.name, style: context.text.headlineLarge),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${site.region}, hosted by ${site.host}',
                        style: context.text.bodyLarge?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    RatingLabel(site.id),
                  ],
                ),
                const SizedBox(height: Gap.lg),
                Text(site.about, style: context.text.bodyLarge),
                const SizedBox(height: Gap.lg),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final a in site.amenities) Pill(a.label, icon: a.icon),
                  ],
                ),
                const SectionHeader('Good to know'),
                _Facts(site: site, open: open),
                if (site.nearby.isNotEmpty) ...[
                  const SectionHeader('Nearby'),
                  for (final place in site.nearby)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        spacing: 12,
                        children: [
                          Icon(
                            Icons.place_outlined,
                            size: 20,
                            color: context.colors.primary,
                          ),
                          Expanded(child: Text(place)),
                        ],
                      ),
                    ),
                ],
                _Reviews(site: site),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.site, required this.open});

  final Campsite site;
  final bool open;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: Column(
      children: [
        for (final (i, (icon, title, text)) in [
          (
            Icons.event_rounded,
            site.isAllYear
                ? 'Open all year'
                : 'Open ${monthName(site.openMonth)} to '
                      '${monthName(site.closeMonth)}',
            open
                ? 'Minimum stay ${site.minNights} '
                      'night${site.minNights == 1 ? '' : 's'}'
                : 'Closed now, book ahead for the season',
          ),
          (
            Icons.schedule_rounded,
            'Check-in from 14:00',
            'Check-out by 11:00, later as an extra',
          ),
          (
            Icons.undo_rounded,
            '${site.policy.label} cancellation',
            site.policy.summary,
          ),
          (Icons.rule_rounded, 'House rules', '${site.houseRules.join('. ')}.'),
        ].indexed) ...[
          if (i > 0) const Divider(indent: 38),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 14,
              children: [
                Icon(icon, size: 23, color: context.colors.primary),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: context.text.titleSmall),
                      Text(
                        text,
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

class _Reviews extends StatelessWidget {
  const _Reviews({required this.site});

  final Campsite site;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<SiteReview>>();
    final reviews = cubit.items.where((r) => r.siteId == site.id).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          reviews.isEmpty
              ? 'No reviews yet'
              : '${context.watchRating(site.id).toStringAsFixed(1)} from '
                    '${reviews.length} '
                    'camper${reviews.length == 1 ? '' : 's'}',
        ),
        for (final r in reviews)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RowTile(
                    padding: EdgeInsets.zero,
                    leading: Avatar(r.author, size: 40),
                    title: r.bookingId.isEmpty ? r.author : '${r.author} (you)',
                    subtitle: Fmt.ago(r.date),
                    trailing: r.bookingId.isEmpty
                        ? RatingStars(r.stars.toDouble())
                        : IconButton(
                            tooltip: 'Delete my review',
                            onPressed: () {
                              cubit.remove(r.id);
                              showUndo(
                                context,
                                'Review deleted',
                                () => cubit.add(r),
                              );
                            },
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                            ),
                          ),
                  ),
                  const SizedBox(height: 10),
                  Text(r.text, style: context.text.bodyLarge),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

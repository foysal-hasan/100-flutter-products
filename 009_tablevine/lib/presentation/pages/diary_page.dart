import 'package:tablevine/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/clock.dart';
import '../../domain/venue.dart';
import '../../domain/visit.dart';
import '../formatting.dart';
import 'visit_page.dart';

class DiaryPage extends StatelessWidget {
  const DiaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final venues = context.watch<CollectionCubit<Venue>>();
    final bookings = context.watch<CollectionCubit<Booking>>().items;
    return Scaffold(
      appBar: AppBar(title: const Text('Dining diary')),
      body: CollectionView<Visit>(
        builder: (context, all) {
          final visits = [...all]..sort((a, b) => b.at.compareTo(a.at));
          final stats = DiningStats.from(visits, venues.items, now);
          final open = unwrittenVisits(bookings, visits, now);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              Row(
                spacing: Gap.md,
                children: [
                  for (final (label, value) in [
                    ('Evenings', '${stats.visits}'),
                    ('Per person', usd((stats.perPerson / 100).round() * 100)),
                    ('Avg stars', stats.averageStars.toStringAsFixed(1)),
                  ])
                    Expanded(
                      child: StatTile(label: label, value: value),
                    ),
                ],
              ),
              const SizedBox(height: Gap.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Evenings out, last six months',
                      style: context.text.titleSmall,
                    ),
                    const SizedBox(height: Gap.md),
                    BarChart(
                      height: 130,
                      highlight: stats.months.length - 1,
                      format: (v) => '${v.round()}',
                      points: [
                        for (final (month, count) in stats.months)
                          ChartPoint(
                            Fmt.pattern('MMM', month),
                            count.toDouble(),
                          ),
                      ],
                    ),
                    if (stats.byCuisine.isNotEmpty) ...[
                      const Divider(height: 32),
                      Text(
                        'You keep going back for '
                        '${stats.byCuisine.first.$1} food, '
                        '${countLabel(stats.byCuisine.first.$2, 'time')}.',
                        style: context.text.bodyLarge,
                      ),
                    ],
                  ],
                ),
              ),
              if (open.isNotEmpty) ...[
                const SectionHeader('Waiting for a few words'),
                for (final b in open)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.md),
                    child: AppCard(
                      color: context.colors.primary.withValues(alpha: 0.08),
                      onTap: () => context.push<void>(VisitPage(booking: b)),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${b.venueName}, ${dayLabel(b.at)}',
                              style: context.text.titleSmall,
                            ),
                          ),
                          const Icon(Icons.edit_outlined, size: 20),
                        ],
                      ),
                    ),
                  ),
              ],
              const SectionHeader('Entries'),
              if (visits.isEmpty)
                const EmptyState(
                  icon: Icons.auto_stories_outlined,
                  title: 'An empty diary',
                  message: 'After a meal, add a line about it.',
                ),
              for (final v in visits)
                _Entry(visit: v, name: venues.byId(v.venueId)?.name),
            ],
          );
        },
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({required this.visit, required this.name});

  final Visit visit;
  final String? name;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(VisitPage(existing: visit)),
    child: Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 5,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name ?? 'Closed restaurant',
                  style: context.text.titleLarge,
                ),
              ),
              RatingStars(visit.stars.toDouble(), size: 15),
            ],
          ),
          Text(
            [
              Fmt.date(visit.at),
              countLabel(visit.party, 'guest'),
              if (visit.spent > 0) '${usd(visit.perPerson)} each',
            ].join(', '),
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (visit.bestDish.isNotEmpty)
            Text(
              visit.bestDish,
              style: context.text.bodyLarge?.copyWith(
                fontFamily: BrandFont.playfairDisplay.family,
                fontStyle: FontStyle.italic,
                color: context.colors.primary,
              ),
            ),
          if (visit.note.isNotEmpty)
            Text(
              visit.note,
              style: context.text.bodyLarge?.copyWith(height: 1.5),
            ),
        ],
      ),
    ),
  );
}

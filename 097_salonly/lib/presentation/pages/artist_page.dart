import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';
import '../salon.dart';
import '../widgets/petal_art.dart';
import '../widgets/service_card.dart';
import 'service_page.dart';

class ArtistPage extends StatelessWidget {
  const ArtistPage({super.key, required this.artistId});

  final String artistId;

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final artist = salon.artist(artistId);
    if (artist == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Artist not found',
        ),
      );
    }
    final reviews = salon.reviewsOf(artistId);
    final stars = averageStars(reviews);
    final services = salon.services.where(
      (s) => s.isActive && artist.categories.contains(s.category),
    );
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 230,
            foregroundColor: Colors.white,
            backgroundColor: artist.categories.first.color,
            flexibleSpace: FlexibleSpaceBar(
              background: PetalArt(
                color: artist.categories.first.color,
                seed: artist.years,
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Avatar(artist.name, size: 88),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        artist.name,
                        style: context.text.headlineSmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        artist.role,
                        style: context.text.bodyMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    _Fact(stars?.toStringAsFixed(1) ?? '-', 'rating'),
                    _Fact('${reviews.length}', 'reviews'),
                    _Fact('${artist.years}', 'years'),
                  ],
                ),
                const SizedBox(height: Gap.lg),
                Text(artist.bio, style: context.text.bodyLarge),
                const SectionHeader('Hours'),
                _Week(artist),
                const SectionHeader('Book with me'),
                for (final s in services)
                  ServiceRow(
                    s,
                    onTap: () => context.push<void>(
                      ServicePage(serviceId: s.id, artistId: artistId),
                    ),
                  ),
                const SectionHeader('What guests say'),
                if (reviews.isEmpty) const Text('No reviews yet.'),
                for (final r in reviews)
                  _ReviewTile(r, salon.clientName(r.clientId)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(value, style: context.text.headlineSmall),
        Text(
          label,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

class _Week extends StatelessWidget {
  const _Week(this.artist);

  final Artist artist;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Gap.sm,
    children: [
      Row(
        spacing: 6,
        children: [
          for (final (i, day) in const [
            'M',
            'T',
            'W',
            'T',
            'F',
            'S',
            'S',
          ].indexed)
            Expanded(
              child: Container(
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: artist.workdays.contains(i + 1)
                      ? context.colors.primary.withValues(alpha: 0.12)
                      : null,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.colors.outlineVariant),
                ),
                child: Text(
                  day,
                  style: context.text.labelLarge?.copyWith(
                    color: artist.workdays.contains(i + 1)
                        ? context.colors.primary
                        : context.colors.onSurfaceVariant.withValues(
                            alpha: 0.5,
                          ),
                  ),
                ),
              ),
            ),
        ],
      ),
      Text(
        '${artist.opens}:00 to ${artist.closes}:00, lunch at '
        '${artist.lunch}:00',
        style: context.text.bodyMedium,
      ),
    ],
  );
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile(this.review, this.name);

  final Review review;
  final String name;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.md),
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Row(
            children: [
              RatingStars(review.stars.toDouble()),
              const Spacer(),
              Text(Fmt.ago(review.at), style: context.text.bodySmall),
            ],
          ),
          if (review.text.isNotEmpty)
            Text(review.text, style: context.text.bodyLarge),
          Text(
            '$name · ${review.serviceName}',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}

import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';
import '../salon.dart';
import 'artist_page.dart';

class ArtistsPage extends StatefulWidget {
  const ArtistsPage({super.key});

  @override
  State<ArtistsPage> createState() => _ArtistsPageState();
}

class _ArtistsPageState extends State<ArtistsPage> {
  Category? _category;

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final visible = salon.artists
        .where((a) => _category == null || a.categories.contains(_category))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('The artists')),
      body: Column(
        children: [
          ChoiceChips<Category?>(
            values: const [null, ...Category.values],
            selected: _category,
            labelOf: (c) => c?.label ?? 'All',
            padding: const EdgeInsets.symmetric(horizontal: 20),
            onSelected: (c) => setState(() => _category = c),
          ),
          Expanded(
            child: CollectionView<Artist>(
              builder: (context, _) => ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: visible.length,
                separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
                itemBuilder: (_, i) => _ArtistCard(visible[i], salon),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArtistCard extends StatelessWidget {
  const _ArtistCard(this.artist, this.salon);

  final Artist artist;
  final Salon salon;

  @override
  Widget build(BuildContext context) {
    final reviews = salon.reviewsOf(artist.id);
    final stars = averageStars(reviews);
    final today = artist.worksOn(DateTime.now());
    return AppCard(
      onTap: () => context.push<void>(ArtistPage(artistId: artist.id)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Gap.lg,
        children: [
          Avatar(artist.name, size: 68),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Gap.xs,
              children: [
                Text(artist.name, style: context.text.titleLarge),
                Text('${artist.role} · ${artist.years} years'),
                if (stars != null)
                  Row(
                    spacing: 6,
                    children: [
                      RatingStars(stars),
                      Text(
                        '${stars.toStringAsFixed(1)} (${reviews.length})',
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Pill(
                      today ? 'In today' : 'Off today',
                      color: today
                          ? const Color(0xFF6B8F71)
                          : context.colors.onSurfaceVariant,
                    ),
                    for (final c in artist.categories)
                      Pill(c.label, color: c.color),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import '../widgets/office_view.dart';
import '../widgets/poster.dart';
import '../widgets/review_tile.dart';
import 'person_page.dart';
import 'reviews_page.dart';
import 'showtimes_page.dart';

class MoviePage extends StatelessWidget {
  const MoviePage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final office = context.watchOffice();
    final movie = office.movie(id);
    if (movie == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.movie_outlined,
          title: 'Film not found',
        ),
      );
    }
    final isOut = movie.isReleased(DateTime.now());
    final isSaved = office.isWatchlisted(id);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: isSaved ? 'Remove from saved' : 'Save film',
            onPressed: () => context.toggleSaved(movie),
            icon: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: isOut
              ? FilledButton(
                  onPressed: () =>
                      context.push<void>(ShowtimesPage(movieId: id)),
                  child: const Text('Choose a showtime'),
                )
              : FilledButton.icon(
                  onPressed: () => context.toggleSaved(movie),
                  icon: Icon(
                    isSaved ? Icons.check_rounded : Icons.bookmark_add_outlined,
                  ),
                  label: Text(
                    isSaved
                        ? 'Saved for ${Fmt.dayMonth(movie.releaseDate)}'
                        : 'Save for ${Fmt.dayMonth(movie.releaseDate)}',
                  ),
                ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          _Header(office: office, movie: movie),
          const SizedBox(height: 20),
          Text(
            movie.synopsis,
            style: context.text.bodyLarge?.copyWith(height: 1.5),
          ),
          const SectionHeader('Cast and crew'),
          _People(movie: movie),
          if (isOut) _Reviews(office: office, movie: movie),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.office, required this.movie});

  final BoxOffice office;
  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final isOut = movie.isReleased(DateTime.now());
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: 150,
          height: 220,
          child: Poster(movie: movie, radius: 18),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(movie.title, style: context.text.headlineSmall),
              const SizedBox(height: 10),
              for (final line in [
                movie.genre,
                movie.runtime,
                movie.isAdultsOnly
                    ? 'Rated R, 16 and over'
                    : 'Rated ${movie.certificate}',
              ])
                Text(
                  line,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              const SizedBox(height: 10),
              if (isOut)
                Row(
                  children: [
                    Icon(Icons.star_rounded, color: context.amber),
                    const SizedBox(width: 4),
                    Text(
                      office.ratingOf(movie).toStringAsFixed(1),
                      style: context.text.titleLarge,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        Fmt.compact(movie.ratingCount),
                        style: context.text.bodySmall,
                      ),
                    ),
                  ],
                )
              else
                Pill('Opens ${Fmt.date(movie.releaseDate)}'),
            ],
          ),
        ),
      ],
    );
  }
}

class _People extends StatelessWidget {
  const _People({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 122,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (final person in [
          CastMember(movie.director, 'Director'),
          ...movie.cast,
        ])
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => context.push<void>(PersonPage(name: person.name)),
            child: SizedBox(
              width: 98,
              child: Column(
                children: [
                  Avatar(person.name, size: 60),
                  const SizedBox(height: 8),
                  Text(
                    person.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelMedium,
                  ),
                  Text(
                    person.role,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class _Reviews extends StatelessWidget {
  const _Reviews({required this.office, required this.movie});

  final BoxOffice office;
  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final reviews = office.reviewsOf(movie.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          'Reviews',
          actionLabel: reviews.isEmpty ? 'Write one' : 'See all',
          onAction: () => context.push<void>(ReviewsPage(movieId: movie.id)),
        ),
        if (reviews.isEmpty)
          const Text('No written reviews yet.')
        else
          for (final review in reviews.take(2)) ReviewTile(review: review),
      ],
    );
  }
}

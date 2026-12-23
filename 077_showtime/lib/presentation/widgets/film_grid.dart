import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import '../pages/movie_page.dart';
import 'poster.dart';
import 'office_view.dart';

/// Poster grid for use inside a scrolling page.
class FilmGrid extends StatelessWidget {
  const FilmGrid({super.key, required this.office, required this.films});

  final BoxOffice office;
  final List<Movie> films;

  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 200,
      mainAxisExtent: 292,
      crossAxisSpacing: 14,
      mainAxisSpacing: 18,
    ),
    itemCount: films.length,
    itemBuilder: (context, i) => _FilmCell(office: office, film: films[i]),
  );
}

class _FilmCell extends StatelessWidget {
  const _FilmCell({required this.office, required this.film});

  final BoxOffice office;
  final Movie film;

  @override
  Widget build(BuildContext context) {
    final isOut = film.isReleased(DateTime.now());
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => context.push<void>(MoviePage(id: film.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Poster(movie: film, showTitle: true),
                if (office.isWatchlisted(film.id))
                  const Positioned(
                    top: 8,
                    right: 8,
                    child: Icon(Icons.bookmark_rounded, color: Colors.white),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (isOut) ...[
                Icon(Icons.star_rounded, size: 17, color: context.amber),
                const SizedBox(width: 3),
                Text(
                  office.ratingOf(film).toStringAsFixed(1),
                  style: context.text.labelLarge,
                ),
              ] else
                Text(
                  'From ${Fmt.dayMonth(film.releaseDate)}',
                  style: context.text.labelLarge,
                ),
              const Spacer(),
              Text(film.certificate, style: context.text.labelMedium),
            ],
          ),
          Text(
            '${film.genre}, ${film.runtime}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

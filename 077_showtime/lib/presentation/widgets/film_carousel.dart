import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import '../pages/movie_page.dart';
import '../pages/showtimes_page.dart';
import 'poster.dart';

/// Swipeable posters of current films with a booking shortcut.
class FilmCarousel extends StatefulWidget {
  const FilmCarousel({super.key, required this.office, required this.films});

  final BoxOffice office;
  final List<Movie> films;

  @override
  State<FilmCarousel> createState() => _FilmCarouselState();
}

class _FilmCarouselState extends State<FilmCarousel> {
  final _controller = PageController(viewportFraction: 0.66);
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final films = widget.films;
    if (films.isEmpty) {
      return const EmptyState(
        icon: Icons.movie_outlined,
        title: 'No films this week',
      );
    }
    final film = films[_index.clamp(0, films.length - 1)];
    return Column(
      children: [
        SizedBox(
          height: 352,
          child: PageView.builder(
            controller: _controller,
            onPageChanged: (i) => setState(() => _index = i),
            itemCount: films.length,
            itemBuilder: (context, i) => AnimatedScale(
              scale: i == _index ? 1 : 0.88,
              duration: const Duration(milliseconds: 250),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: GestureDetector(
                  onTap: () => context.push<void>(MoviePage(id: films[i].id)),
                  child: Poster(movie: films[i], radius: 24, showTitle: true),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          '${film.genre}, ${film.runtime}, ${film.certificate}',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RatingStars(widget.office.ratingOf(film), size: 20),
            const SizedBox(width: 8),
            Text(
              widget.office.ratingOf(film).toStringAsFixed(1),
              style: context.text.titleSmall,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () =>
                  context.push<void>(ShowtimesPage(movieId: film.id)),
              child: const Text('Get tickets'),
            ),
          ),
        ),
      ],
    );
  }
}

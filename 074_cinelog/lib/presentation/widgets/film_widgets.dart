import 'dart:math' as math;

import 'package:cinelog/core/core.dart';

import '../../domain/film.dart';
import '../film_context.dart';
import '../pages/film_page.dart';
import 'poster_painter.dart';

extension GenreStyle on Genre {
  Color get color => switch (this) {
    Genre.drama => const Color(0xFF5B8DB8),
    Genre.sciFi => const Color(0xFF7C6BFF),
    Genre.thriller => const Color(0xFFD64561),
    Genre.comedy => const Color(0xFFE8A33D),
    Genre.animation => const Color(0xFF2FB8A3),
    Genre.romance => const Color(0xFFE07FB0),
  };
}

/// Illustrated film poster. The title is set in type once there is room.
class Poster extends StatelessWidget {
  const Poster(this.film, {super.key, this.radius = 6});

  final Film film;
  final double radius;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 2 / 3,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CustomPaint(
        painter: PosterPainter(
          motif: film.motif,
          color: Color(film.colorValue),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            if (width < 84) return const SizedBox.expand();
            // Shrinks the type so that the longest word fits on one line.
            final longest = film.title
                .split(' ')
                .fold<int>(1, (n, word) => word.length > n ? word.length : n);
            final fontSize = math.min(width * .105, width * 1.2 / longest);
            return Container(
              alignment: Alignment.bottomLeft,
              padding: EdgeInsets.all(width * .07),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(0, .1),
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xB3000000)],
                ),
              ),
              child: Text(
                film.title.toUpperCase(),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleLarge?.copyWith(
                  fontSize: fontSize,
                  height: 1.02,
                  fontWeight: FontWeight.w800,
                  letterSpacing: width * .003,
                  color: Colors.white,
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

/// Poster that opens its film, with a mark once it was seen.
class PosterCard extends StatelessWidget {
  const PosterCard(this.film, {super.key});

  final Film film;

  @override
  Widget build(BuildContext context) {
    final stars = context.diary.starsFor(film.id);
    return Semantics(
      button: true,
      label: film.title,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () => context.push<void>(FilmPage(filmId: film.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Poster(film),
            const SizedBox(height: 6),
            if (stars != null)
              RatingStars(stars, size: 14)
            else
              Row(
                children: [
                  if (film.onWatchlist) ...[
                    Icon(
                      Icons.bookmark_rounded,
                      size: 14,
                      color: context.colors.tertiary,
                    ),
                    const SizedBox(width: 3),
                  ],
                  Flexible(
                    child: Text(
                      '${film.minutes} min',
                      maxLines: 1,
                      style: context.text.bodySmall?.copyWith(
                        fontSize: 11,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Grid delegate shared by every poster grid.
const posterGrid = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 140,
  childAspectRatio: .575,
  mainAxisSpacing: 14,
  crossAxisSpacing: 10,
);

/// Film in a list with a small poster.
class FilmRow extends StatelessWidget {
  const FilmRow(this.film, {super.key, this.caption, this.trailing, this.lead});

  final Film film;
  final String? caption;
  final Widget? trailing;

  /// Shown before the poster, for ranks.
  final Widget? lead;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(8),
    onTap: () => context.push<void>(FilmPage(filmId: film.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          ?lead,
          SizedBox(width: 50, child: Poster(film, radius: 4)),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  film.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium?.copyWith(height: 1.2),
                ),
                const SizedBox(height: 2),
                Text(
                  caption ??
                      '${film.year} · ${film.director} · ${film.minutes} min',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    ),
  );
}

/// Large stars that accept half steps by tap or drag.
class StarInput extends StatelessWidget {
  const StarInput({super.key, required this.value, required this.onChanged});

  final double value;
  final ValueChanged<double> onChanged;

  static const _size = 48.0;

  @override
  Widget build(BuildContext context) {
    void pick(Offset at) {
      final half = (at.dx / (_size / 2)).ceil().clamp(1, 10);
      if (half / 2 != value) onChanged(half / 2);
    }

    return Semantics(
      slider: true,
      label: 'Rating',
      value: '$value stars',
      increasedValue: '${(value + .5).clamp(.5, 5)} stars',
      decreasedValue: '${(value - .5).clamp(.5, 5)} stars',
      onIncrease: () => onChanged((value + .5).clamp(.5, 5)),
      onDecrease: () => onChanged((value - .5).clamp(.5, 5)),
      child: GestureDetector(
        key: const ValueKey('star_input'),
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) => pick(d.localPosition),
        onHorizontalDragUpdate: (d) => pick(d.localPosition),
        child: IgnorePointer(child: RatingStars(value, size: _size)),
      ),
    );
  }
}

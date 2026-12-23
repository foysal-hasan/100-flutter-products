import 'package:meetcircle/core/core.dart';

import '../../domain/meetup.dart';
import 'cover_art.dart';

/// Wall of event posters for onboarding and sign-in.
class PosterArtwork extends StatelessWidget {
  const PosterArtwork({super.key, this.isWide = false});

  /// One row instead of a tall wall.
  final bool isWide;

  Widget _poster(Category category, int seed, {int flex = 1}) => Expanded(
    flex: flex,
    child: CoverArt(category: category, seed: seed, radius: 24),
  );

  @override
  Widget build(BuildContext context) => isWide
      ? Row(
          spacing: 10,
          children: [
            _poster(Category.music, 4, flex: 3),
            _poster(Category.games, 12, flex: 2),
            _poster(Category.outdoors, 8, flex: 2),
          ],
        )
      : Column(
          spacing: 10,
          children: [
            Expanded(
              flex: 4,
              child: Row(
                spacing: 10,
                children: [
                  _poster(Category.music, 4, flex: 3),
                  _poster(Category.games, 12, flex: 2),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Row(
                spacing: 10,
                children: [
                  _poster(Category.tech, 21, flex: 2),
                  _poster(Category.outdoors, 8, flex: 3),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Row(
                spacing: 10,
                children: [
                  _poster(Category.food, 3, flex: 3),
                  _poster(Category.art, 5, flex: 2),
                ],
              ),
            ),
          ],
        );
}

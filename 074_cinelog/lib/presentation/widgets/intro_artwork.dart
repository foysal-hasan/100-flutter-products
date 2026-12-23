import 'package:cinelog/core/core.dart';

import '../../domain/film.dart';
import 'film_widgets.dart';

Film _film(String title, String motif, int color) => Film(
  id: title,
  title: title,
  director: '',
  releasedOn: DateTime(2024),
  minutes: 0,
  genre: Genre.drama,
  synopsis: '',
  motif: motif,
  colorValue: color,
);

/// Wall of posters, used by onboarding and sign-in.
class PosterWallArtwork extends StatelessWidget {
  const PosterWallArtwork({super.key});

  static final _films = [
    _film('The Kite Engineer', 'kite', 0xFF1B998B),
    _film('Tomorrow, Lisbeth', 'letter', 0xFFC8558B),
    _film('Glass Witness', 'tower', 0xFF8D1C3D),
    _film('Paper Ocean', 'boat', 0xFF2A7FBA),
    _film('The Salt Line', 'horizon', 0xFF9C5B3B),
    _film('The Borrowed Moon', 'moon', 0xFF4B3F9B),
    _film('Moss', 'leaf', 0xFF4C8C3F),
    _film('Night Tenant', 'door', 0xFF513252),
    _film('Seven Umbrellas', 'umbrella', 0xFFB5476B),
  ];

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: ColoredBox(
      color: const Color(0xFF1B1B22),
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: 330,
          height: 400,
          child: OverflowBox(
            maxWidth: 460,
            maxHeight: 760,
            child: Transform.rotate(
              angle: .12,
              child: Row(
                spacing: 12,
                children: [
                  for (var column = 0; column < 3; column++)
                    Expanded(
                      child: Transform.translate(
                        offset: Offset(0, column == 1 ? 60 : -20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 12,
                          children: [
                            for (var row = 0; row < 3; row++)
                              Poster(_films[row * 3 + column], radius: 8),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A diary entry, used by onboarding.
class EntryArtwork extends StatelessWidget {
  const EntryArtwork({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      color: const Color(0xFFE50914),
    ),
    alignment: Alignment.center,
    child: FittedBox(
      child: Container(
        width: 300,
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF17171C),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: SizedBox(
                width: 150,
                child: Poster(
                  _film('The Kite Engineer', 'kite', 0xFF1B998B),
                  radius: 8,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Center(child: RatingStars(4.5, size: 38)),
            const SizedBox(height: 14),
            const Text(
              'Every frame could be a print on my wall.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 17, height: 1.35),
            ),
          ],
        ),
      ),
    ),
  );
}

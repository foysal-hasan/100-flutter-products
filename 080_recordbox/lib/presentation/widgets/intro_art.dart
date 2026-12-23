import 'package:recordbox/core/core.dart';

import 'cover_art.dart';
import 'turntable.dart';

/// Four sleeves in a staggered grid.
class CrateArt extends StatelessWidget {
  const CrateArt({super.key});

  static const _covers = [
    ('Amber Rooms', 'The Velvet Tram', 0xFFC2410C, 1972),
    ('Low Orbit', 'Cass Merrin Trio', 0xFF1D4ED8, 1964),
    ('Glass Nights', 'Yuna Sato', 0xFF7E22CE, 1983),
    ('Third Mainland', 'Lagos Island Band', 0xFF059669, 1977),
    ('Hot Wax Parade', 'Disco Meridian', 0xFFDB2777, 1979),
    ('Sunday Freight', 'Eli Tanner', 0xFF92400E, 1969),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final isWide = box.maxWidth / box.maxHeight > 1.5;
      final columns = isWide ? 3 : 2;
      final count = isWide ? 3 : 4;
      final size = isWide
          ? (box.maxWidth - 24) / 3
          : ((box.maxHeight - 34) / 2).clamp(0.0, (box.maxWidth - 12) / 2);
      return Center(
        child: SizedBox(
          width: size * columns + 12 * (columns - 1),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 12,
            children: [
              for (var column = 0; column < columns; column++)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 12,
                    children: [
                      if (column == 0 && !isWide) const SizedBox(height: 8),
                      for (var i = column; i < count; i += columns)
                        CoverArt(
                          title: _covers[i].$1,
                          artist: _covers[i].$2,
                          color: _covers[i].$3,
                          year: _covers[i].$4,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// The deck with a record halfway through.
class DeckArt extends StatelessWidget {
  const DeckArt({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: Turntable(
      color: Color(0xFFC2410C),
      progress: 0.4,
      isPlaying: true,
      rpm: 33,
    ),
  );
}

/// A wanted sleeve with a price tag.
class HuntArt extends StatelessWidget {
  const HuntArt({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: AspectRatio(
      aspectRatio: 1,
      child: Stack(
        children: [
          const Padding(
            padding: EdgeInsets.all(24),
            child: CoverArt(
              title: 'Blue Hour Live',
              artist: 'Cass Merrin Trio',
              color: 0xFF1E3A8A,
              year: 1967,
            ),
          ),
          Positioned(
            right: 0,
            bottom: 34,
            child: Transform.rotate(
              angle: -0.08,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: context.colors.tertiary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'VG+ copy\nwithin your limit',
                  style: context.text.titleMedium?.copyWith(
                    color: context.colors.onTertiary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

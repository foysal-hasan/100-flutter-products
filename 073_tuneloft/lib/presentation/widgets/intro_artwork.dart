import 'package:tuneloft/core/core.dart';

import 'covers.dart';

/// A record sliding out of its sleeve, used by onboarding and sign-in.
class RecordArtwork extends StatelessWidget {
  const RecordArtwork({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      color: const Color(0xFF1DB954),
    ),
    clipBehavior: Clip.antiAlias,
    child: const FittedBox(
      child: SizedBox(
        width: 360,
        height: 300,
        child: Stack(
          children: [
            Positioned(
              left: 132,
              top: 50,
              width: 200,
              height: 200,
              child: _Record(),
            ),
            Positioned(
              left: 36,
              top: 44,
              width: 212,
              height: 212,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x55000000),
                      blurRadius: 22,
                      offset: Offset(0, 12),
                    ),
                  ],
                ),
                child: Sleeve(motif: 'moons', colorValue: 0xFF3B5BDB),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Record extends StatelessWidget {
  const _Record();

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      for (final (size, color) in const [
        (1.0, Color(0xFF14171A)),
        (.86, Color(0xFF20252A)),
        (.84, Color(0xFF14171A)),
        (.68, Color(0xFF20252A)),
        (.66, Color(0xFF14171A)),
        (.5, Color(0xFF20252A)),
        (.48, Color(0xFF14171A)),
        (.34, Color(0xFFFF7A59)),
        (.05, Color(0xFF14171A)),
      ])
        FractionallySizedBox(
          widthFactor: size,
          heightFactor: size,
          child: DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
        ),
    ],
  );
}

/// Lyrics with one line lit, used by onboarding.
class LyricsArtwork extends StatelessWidget {
  const LyricsArtwork({super.key});

  static const _lines = [
    'There\'s a crack by the depot wall',
    'Where the rain likes to stay',
    'Something green about two inches tall',
    'Didn\'t ask, grew anyway',
    'Concrete bloom',
  ];

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(26),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      color: const Color(0xFF8A3206),
    ),
    child: FittedBox(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        width: 290,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              width: 84,
              height: 84,
              child: Sleeve(motif: 'bloom', colorValue: 0xFFE8590C),
            ),
            const SizedBox(height: 22),
            for (final (i, line) in _lines.indexed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Text(
                  line,
                  style: context.text.headlineSmall?.copyWith(
                    height: 1.2,
                    color: Colors.white.withValues(alpha: i == 2 ? 1 : .5),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

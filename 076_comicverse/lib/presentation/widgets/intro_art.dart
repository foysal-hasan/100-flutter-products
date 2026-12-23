import 'package:comicverse/core/core.dart';

import 'comic_art.dart';
import 'ink.dart';

/// Onboarding and sign-in artwork: a page of panels from the app's own reader.
class IntroArt extends StatelessWidget {
  const IntroArt({super.key, required this.scene});

  final int scene;

  @override
  Widget build(BuildContext context) => switch (scene) {
    0 => const Column(
      spacing: 8,
      children: [
        Expanded(
          flex: 5,
          child: ComicPanel(
            color: Color(0xFFE11D48),
            seed: 11,
            line: 'It has been sixty-one days without rain.',
          ),
        ),
        Expanded(
          flex: 4,
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                flex: 3,
                child: ComicPanel(
                  color: Color(0xFF2563EB),
                  seed: 4,
                  genre: 'Sci-Fi',
                  line: 'You hear that?',
                ),
              ),
              Expanded(
                flex: 2,
                child: ComicPanel(
                  color: Color(0xFFC2410C),
                  seed: 8,
                  genre: 'Action',
                  line: 'KRAKOOM!',
                ),
              ),
            ],
          ),
        ),
      ],
    ),
    1 => const _Longbox(),
    2 => const _ReleaseWeek(),
    _ => const Row(
      spacing: 8,
      children: [
        Expanded(
          flex: 3,
          child: ComicPanel(
            color: Color(0xFFE11D48),
            seed: 21,
            line: 'Previously, in ComicVerse...',
          ),
        ),
        Expanded(
          flex: 2,
          child: ComicPanel(
            color: Color(0xFF166534),
            seed: 5,
            genre: 'Horror',
            line: 'You came back.',
          ),
        ),
      ],
    ),
  };
}

/// Inked panel with a speech balloon.
class ComicPanel extends StatelessWidget {
  const ComicPanel({
    super.key,
    required this.color,
    required this.seed,
    required this.line,
    this.genre = 'Hero',
  });

  final Color color;
  final int seed;
  final String line;
  final String genre;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(border: Border.all(color: inkColor, width: 3)),
    child: Stack(
      fit: StackFit.expand,
      children: [
        ComicArt(color: color, seed: seed, genre: genre),
        Align(
          alignment: seed.isEven ? Alignment.topLeft : Alignment.topRight,
          child: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            constraints: const BoxConstraints(maxWidth: 190),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: inkColor, width: 2),
            ),
            child: Text(
              line,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelMedium?.copyWith(
                color: inkColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Covers standing in an open cardboard box.
class _Longbox extends StatelessWidget {
  const _Longbox();

  static const _covers = [
    (Color(0xFF2563EB), 'Sci-Fi'),
    (Color(0xFF166534), 'Horror'),
    (Color(0xFFC2410C), 'Action'),
    (Color(0xFFE11D48), 'Hero'),
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth;
      final h = box.maxHeight;
      return Stack(
        children: [
          for (final (i, (color, genre)) in _covers.indexed)
            Positioned(
              left: w * (0.08 + i * 0.13),
              top: h * (0.02 + i * 0.07),
              width: w * 0.44,
              height: h * 0.62,
              child: Transform.rotate(
                angle: -0.06 + i * 0.03,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    border: Border.all(color: inkColor, width: 3),
                  ),
                  child: ComicArt(color: color, seed: 14 + i, genre: genre),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: h * 0.4,
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFF1E4C3),
                border: Border.all(color: inkColor, width: 3),
              ),
              child: Container(
                color: captionYellow,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Text(
                  'CURRENT RUNS\nA to M',
                  textAlign: TextAlign.center,
                  style: context.text.titleMedium?.copyWith(
                    color: inkColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// A week strip with Wednesday circled.
class _ReleaseWeek extends StatelessWidget {
  const _ReleaseWeek();

  @override
  Widget build(BuildContext context) => Column(
    spacing: 8,
    children: [
      const Expanded(
        child: ComicPanel(
          color: Color(0xFF0891B2),
          seed: 31,
          line: 'New comics today!',
        ),
      ),
      SizedBox(
        height: 84,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            for (final (i, day) in ['M', 'T', 'W', 'T', 'F'].indexed)
              Expanded(
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == 2 ? context.colors.primary : Colors.white,
                    border: Border.all(color: inkColor, width: 3),
                  ),
                  child: Text(
                    day,
                    style: context.text.headlineSmall?.copyWith(
                      color: i == 2 ? Colors.white : inkColor,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

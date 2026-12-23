import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import 'art_canvas.dart';
import 'room_view.dart';

/// Nine relatives of one recipe.
class VariationArt extends StatelessWidget {
  const VariationArt({super.key});

  static const _root = ArtRecipe(
    style: ArtStyle.petals,
    seed: 640,
    hue: 18,
    contrast: 0.15,
  );

  @override
  Widget build(BuildContext context) {
    final works = [_root, ..._root.variations()];
    return Column(
      spacing: 8,
      children: [
        for (var row = 0; row < 3; row++)
          Expanded(
            child: Row(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: ArtCanvas(
                      works[row * 3 + i].copyWith(
                        style: ArtStyle.values[(row * 2 + i * 5) % 6],
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Gallery wall with three spot-lit works.
class WallArt extends StatelessWidget {
  const WallArt({super.key});

  static const _works = [
    ArtRecipe(
      style: ArtStyle.flow,
      seed: 296,
      hue: 235,
      density: 0.9,
      contrast: 0.9,
    ),
    ArtRecipe(style: ArtStyle.orbits, seed: 37, hue: 215, contrast: 0.8),
    ArtRecipe(
      style: ArtStyle.waves,
      seed: 185,
      hue: 8,
      density: 0.8,
      contrast: 0.9,
    ),
  ];

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFF23313A),
    child: Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              spacing: 16,
              children: [
                for (final work in _works)
                  Expanded(
                    child: FramedArt(recipe: work, frame: PrintFrame.white),
                  ),
              ],
            ),
          ),
        ),
        Container(height: 5, color: const Color(0xFF17212A)),
        Container(height: 44, color: const Color(0xFFB99B78)),
      ],
    ),
  );
}

/// A framed print above a sofa.
class RoomArt extends StatelessWidget {
  const RoomArt({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: RoomView(
      recipe: ArtRecipe(
        style: ArtStyle.petals,
        seed: 640,
        hue: 128,
        density: 0.6,
        contrast: 0.18,
      ),
      frame: PrintFrame.oak,
      size: PrintSize.large,
    ),
  );
}

/// Sign-in header: a strip of six styles.
class StyleStrip extends StatelessWidget {
  const StyleStrip({super.key});

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, style) in ArtStyle.values.indexed)
        Expanded(
          child: ArtCanvas(
            ArtRecipe(
              style: style,
              seed: 120 + i * 41,
              hue: 12 + i * 34,
              density: 0.35,
              contrast: i.isOdd ? 0.88 : 0.15,
            ),
          ),
        ),
    ],
  );
}

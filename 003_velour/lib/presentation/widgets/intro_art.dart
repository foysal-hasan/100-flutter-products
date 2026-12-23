import 'package:velour/core/core.dart';

import '../../domain/garment.dart';
import 'garment_art.dart';

/// A brass rail with a small capsule, used on the intro and sign-in pages.
class IntroArt extends StatelessWidget {
  const IntroArt({super.key});

  static const _rails = [
    [
      (GarmentCut.coat, Color(0xFFB58B5E)),
      (GarmentCut.dress, Color(0xFF7A1E32)),
      (GarmentCut.jacket, Color(0xFF2B2F3A)),
    ],
    [
      (GarmentCut.knit, Color(0xFF5C6448)),
      (GarmentCut.trousers, Color(0xFF3C3E44)),
      (GarmentCut.skirt, Color(0xFFB4583A)),
    ],
  ];

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: paper,
    child: LayoutBuilder(
      builder: (context, box) => Column(
        children: [
          for (final rail in _rails.take(box.maxHeight > box.maxWidth ? 2 : 1))
            Expanded(child: _Rail(rail)),
        ],
      ),
    ),
  );
}

class _Rail extends StatelessWidget {
  const _Rail(this.pieces);

  final List<(GarmentCut, Color)> pieces;

  static const _brass = Color(0xFFB08D57);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: Column(
      children: [
        Container(height: 4, color: _brass),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (cut, colour) in pieces)
                  Expanded(
                    child: Column(
                      children: [
                        Container(width: 2, height: 10, color: _brass),
                        Flexible(
                          child: GarmentArt(cut: cut, colour: colour),
                        ),
                      ],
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

import 'package:plantora/core/core.dart';

import '../../domain/plant.dart';
import 'plant_art.dart';

/// Shelves of potted plants at a window, used on the intro and sign-in pages.
class IntroArt extends StatelessWidget {
  const IntroArt({super.key, this.rows = 2});

  final int rows;

  static const _plants = [
    (PlantForm.split, Color(0xFFC8553D)),
    (PlantForm.lily, Color(0xFF3D5A80)),
    (PlantForm.rosette, Color(0xFFE9C46A)),
    (PlantForm.palm, Color(0xFF6D597A)),
    (PlantForm.round, Color(0xFFD98E4A)),
    (PlantForm.trailing, Color(0xFFF1E7D0)),
  ];

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(36),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFDDEBD6), Color(0xFFA9CDB0)],
        ),
      ),
      child: Column(
        children: [
          for (var row = 0; row < rows; row++) ...[
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final (form, pot) in _plants.skip(row * 3).take(3))
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: PlantArt.raw(form: form, pot: pot),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Container(height: 12, color: const Color(0xFFB98555)),
          ],
          if (rows > 1) const SizedBox(height: 26),
        ],
      ),
    ),
  );
}

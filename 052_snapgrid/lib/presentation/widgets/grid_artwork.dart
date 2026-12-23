import 'package:snapgrid/core/core.dart';

import '../../domain/photo.dart';
import 'photo_view.dart';

/// Mosaic of photos for onboarding and sign-in.
class GridArtwork extends StatelessWidget {
  const GridArtwork({super.key, this.isWide = false});

  /// One row instead of a tall mosaic.
  final bool isWide;

  static const _photos = [
    Photo(scene: Scene.peaks, light: Light.dusk, seed: 11),
    Photo(scene: Scene.ocean, light: Light.dawn, seed: 14),
    Photo(scene: Scene.city, light: Light.night, seed: 13),
    Photo(scene: Scene.forest, light: Light.mist, seed: 15),
    Photo(scene: Scene.dunes, light: Light.day, seed: 16),
  ];

  Widget _tile(int index, {int flex = 1}) => Expanded(
    flex: flex,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: PhotoView(_photos[index]),
    ),
  );

  @override
  Widget build(BuildContext context) => isWide
      ? Row(
          spacing: 8,
          children: [_tile(1, flex: 2), _tile(0, flex: 3), _tile(2, flex: 2)],
        )
      : Row(
          spacing: 8,
          children: [
            Expanded(
              child: Column(
                spacing: 8,
                children: [_tile(0, flex: 3), _tile(3, flex: 2)],
              ),
            ),
            Expanded(
              child: Column(
                spacing: 8,
                children: [_tile(1), _tile(2, flex: 2), _tile(4)],
              ),
            ),
          ],
        );
}

import 'package:velour/core/core.dart';

import '../../domain/garment.dart';
import 'garment_art.dart';

/// Garment on paper, in its first colour unless [colour] is given.
class ProductThumb extends StatelessWidget {
  const ProductThumb({
    super.key,
    required this.garmentId,
    this.colour,
    this.width = 64,
    this.height = 80,
  });

  final String garmentId;
  final String? colour;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final piece = context.watch<CollectionCubit<Garment>>().byId(garmentId);
    return Container(
      width: width,
      height: height,
      color: paper,
      padding: const EdgeInsets.all(6),
      alignment: Alignment.center,
      child: piece == null
          ? const Icon(Icons.checkroom_outlined, color: Color(0xFF7D6A4C))
          : GarmentArt(
              cut: piece.cut,
              colour: Color(
                piece.colourValue(colour ?? piece.colours.keys.first),
              ),
            ),
    );
  }
}

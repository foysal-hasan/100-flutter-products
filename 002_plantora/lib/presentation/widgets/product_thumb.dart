import 'package:plantora/core/core.dart';

import '../../domain/plant.dart';
import '../../domain/product.dart';
import 'plant_art.dart';

/// Small picture of a plant or supply on a soft tile.
class ProductThumb extends StatelessWidget {
  const ProductThumb({super.key, required this.productId, this.size = 64});

  final String productId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final plant = context.watch<CollectionCubit<Plant>>().byId(productId);
    final supply = context.watch<CollectionCubit<Supply>>().byId(productId);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.08),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.colors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: plant != null
          ? PlantArt(plant)
          : supply != null
          ? SupplyArt(supply)
          : const Icon(Icons.grass_rounded),
    );
  }
}

/// Icon of a supply on its label colour.
class SupplyArt extends StatelessWidget {
  const SupplyArt(this.supply, {super.key});

  final Supply supply;

  static IconData iconOf(SupplyKind kind) => switch (kind) {
    SupplyKind.soil => Icons.landscape_rounded,
    SupplyKind.feed => Icons.science_rounded,
    SupplyKind.pot => Icons.local_florist_rounded,
    SupplyKind.tool => Icons.handyman_rounded,
    SupplyKind.protection => Icons.shield_rounded,
  };

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 0.78,
    child: LayoutBuilder(
      builder: (context, box) {
        final color = Color(supply.color);
        final width = box.maxWidth;
        return Column(
          children: [
            Container(
              width: width * 0.42,
              height: box.maxHeight * 0.1,
              decoration: BoxDecoration(
                color: Color.lerp(color, Colors.black, 0.3),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(width * 0.06),
                ),
              ),
            ),
            Expanded(
              child: Container(
                width: width * 0.86,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(width * 0.14),
                ),
                child: Container(
                  width: width * 0.86,
                  height: box.maxHeight * 0.46,
                  color: const Color(0xFFFBF7EC),
                  child: Icon(
                    iconOf(supply.kind),
                    color: color,
                    size: width * 0.4,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

import 'package:solemate/core/core.dart';

import '../../domain/sneaker.dart';
import 'shoe_art.dart';

/// Small shoe picture on a tinted tile. Unknown products show a placeholder.
class ProductThumb extends StatelessWidget {
  const ProductThumb({super.key, required this.productId, this.size = 72});

  final String productId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final shoe = context.watch<CollectionCubit<Sneaker>>().byId(productId);
    final color = shoe == null
        ? context.colors.onSurfaceVariant
        : Color(shoe.colorValue);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.24),
      ),
      child: Center(
        child: shoe == null
            ? const Icon(Icons.image_not_supported_outlined)
            : ShoeArt(shoe, tilt: -0.12),
      ),
    );
  }
}

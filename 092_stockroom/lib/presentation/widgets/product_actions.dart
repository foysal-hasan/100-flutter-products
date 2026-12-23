import 'package:stockroom/core/core.dart';

import '../../domain/movement.dart';
import '../../domain/product.dart';
import '../pages/movement_form_page.dart';
import 'form_fields.dart';

/// Stock in, stock out and transfer buttons.
class ProductActions extends StatelessWidget {
  const ProductActions(this.product, {super.key});

  final Product product;

  @override
  Widget build(BuildContext context) => BottomBar(
    child: Row(
      spacing: 10,
      children: [
        for (final type in [
          MovementType.stockIn,
          MovementType.stockOut,
          MovementType.transfer,
        ])
          Expanded(
            child: FilledButton(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                backgroundColor: type == MovementType.stockIn
                    ? null
                    : context.colors.primary.withValues(alpha: 0.12),
                foregroundColor: type == MovementType.stockIn
                    ? null
                    : context.colors.primary,
              ),
              onPressed: type != MovementType.stockIn && product.isOut
                  ? null
                  : () => context.push<void>(
                      MovementFormPage(type: type, productId: product.id),
                    ),
              child: Text(type.label, maxLines: 1),
            ),
          ),
      ],
    ),
  );
}

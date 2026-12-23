import 'package:forkful/core/core.dart';

import '../../domain/cart.dart';
import '../../domain/restaurant.dart';
import '../cubits/cart_cubit.dart';
import '../formatting.dart';
import 'dish_sheet.dart';
import 'food_art.dart';

/// Cart row. Tapping it edits options, quantity and the kitchen note.
class CartLineTile extends StatelessWidget {
  const CartLineTile({super.key, required this.line, required this.restaurant});

  final CartLine line;
  final Restaurant restaurant;

  Future<void> _edit(BuildContext context) async {
    final cart = context.read<CartCubit>();
    final edited = await context.sheet<CartLine>(
      (_) => DishSheet(
        dish: line.dish,
        color: Color(restaurant.color),
        initial: line,
      ),
    );
    if (edited != null) cart.replace(line.key, edited);
  }

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return InkWell(
      onTap: () => _edit(context),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          spacing: Gap.md,
          children: [
            SizedBox.square(
              dimension: 58,
              child: FoodArt(
                line.dish.art,
                color: Color(restaurant.color),
                radius: 14,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    line.dish.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  if (line.options.isNotEmpty)
                    Text(
                      line.options.map((o) => o.name).join(', '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  if (line.note.isNotEmpty)
                    Text(
                      '"${line.note}"',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted?.copyWith(fontStyle: FontStyle.italic),
                    ),
                  const SizedBox(height: 3),
                  Text(usd(line.total), style: context.text.labelLarge),
                ],
              ),
            ),
            QuantityStepper(
              value: line.quantity,
              min: 0,
              max: Cart.maxPerLine,
              onChanged: (v) =>
                  context.read<CartCubit>().setQuantity(line.key, v),
            ),
          ],
        ),
      ),
    );
  }
}

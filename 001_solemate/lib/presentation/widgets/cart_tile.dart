import 'package:solemate/core/core.dart';

import '../../domain/cart_line.dart';
import '../cubits/cart_cubit.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/drop_page.dart';
import '../pages/sneaker_page.dart';
import 'product_thumb.dart';

class CartTile extends StatelessWidget {
  const CartTile(this.line, {super.key, required this.stock, this.problem});

  final CartLine line;
  final int stock;
  final String? problem;

  Future<void> _remove(BuildContext context) async {
    final cart = context.read<CartCubit>();
    final messenger = ScaffoldMessenger.of(context);
    if (!await cart.remove(line.id)) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${line.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cart.add(line),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final max = stock.clamp(1, CartLine.maxQuantity);
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push<void>(
        line.dropId == null
            ? SneakerPage(shoeId: line.productId)
            : DropPage(dropId: line.dropId!),
      ),
      child: Row(
        spacing: Gap.md,
        children: [
          ProductThumb(productId: line.productId, size: 92),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        line.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _remove(context),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
                Text(
                  problem ??
                      (line.reservedUntil == null
                          ? context.sizes.format(line.size)
                          : '${context.sizes.format(line.size)}, held until '
                                '${Fmt.pattern('EEE HH:mm', line.reservedUntil!)}'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: problem == null
                        ? context.colors.onSurfaceVariant
                        : context.colors.error,
                  ),
                ),
                const SizedBox(height: Gap.sm),
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          Fmt.money(line.total),
                          style: context.text.titleMedium,
                        ),
                      ),
                    ),
                    if (line.dropId == null)
                      QuantityStepper(
                        value: line.quantity,
                        max: max,
                        onChanged: (value) => context.read<CartCubit>().update(
                          line.copyWith(quantity: value),
                        ),
                      )
                    else
                      const Pill('One per person'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

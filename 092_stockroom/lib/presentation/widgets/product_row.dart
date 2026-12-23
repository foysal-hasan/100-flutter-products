import 'package:stockroom/core/core.dart';

import '../../domain/product.dart';
import '../pages/product_page.dart';
import 'category_style.dart';

/// Shelf label with the bin code.
class BinLabel extends StatelessWidget {
  const BinLabel(this.product, {super.key, this.size = 50});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(product.category);
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Text(
                product.bin,
                maxLines: 1,
                style: context.text.titleSmall?.copyWith(fontSize: size * 0.27),
              ),
            ),
          ),
          Container(height: 5, color: color),
        ],
      ),
    );
  }
}

/// Shelf row with fill level. Shows stock at [locationId] when given.
class ProductRow extends StatelessWidget {
  const ProductRow(this.product, {super.key, this.locationId, this.trailing});

  final Product product;
  final String? locationId;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final units = locationId == null
        ? product.quantity
        : product.at(locationId!);
    final color = product.isOut
        ? context.colors.error
        : product.isLow
        ? context.colors.tertiary
        : context.colors.primary;
    return InkWell(
      onTap: () => context.push<void>(ProductPage(productId: product.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        child: Row(
          spacing: 12,
          children: [
            BinLabel(product),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Text(
                    product.sku,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: product.fill,
                    minHeight: 5,
                    borderRadius: BorderRadius.circular(3),
                    color: color,
                    backgroundColor: context.colors.outlineVariant,
                  ),
                ],
              ),
            ),
            trailing ??
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Fmt.number(units),
                      style: context.text.titleLarge?.copyWith(
                        color: product.isLow ? color : null,
                      ),
                    ),
                    Text(
                      product.isOut
                          ? 'out'
                          : product.isLow
                          ? 'low'
                          : 'units',
                      style: context.text.labelSmall?.copyWith(
                        color: product.isLow
                            ? color
                            : context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
          ],
        ),
      ),
    );
  }
}

import 'package:solemate/core/core.dart';

import '../../domain/sneaker.dart';

/// Current price with the earlier price struck through when reduced.
class PriceTag extends StatelessWidget {
  const PriceTag(this.shoe, {super.key, this.style});

  final Sneaker shoe;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = style ?? context.text.titleMedium;
    return Text.rich(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      TextSpan(
        text: Fmt.money(shoe.price, decimals: 0),
        style: base?.copyWith(
          color: shoe.isReduced ? context.colors.primary : null,
        ),
        children: [
          if (shoe.isReduced)
            TextSpan(
              text: '  ${Fmt.money(shoe.previousPrice!, decimals: 0)}',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
                decoration: TextDecoration.lineThrough,
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:gadgetry/core/core.dart';

import 'store_widgets.dart';

/// Itemised total shared by the cart, checkout and orders.
class Bill extends StatelessWidget {
  const Bill({
    super.key,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.credit,
    required this.total,
  });

  final double subtotal;
  final double discount;
  final double shipping;
  final double credit;
  final double total;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      InfoRow('Subtotal', Fmt.money(subtotal)),
      if (discount > 0) InfoRow('Discount', '-${Fmt.money(discount)}'),
      InfoRow('Delivery', shipping == 0 ? 'Free' : Fmt.money(shipping)),
      if (credit > 0)
        InfoRow('Trade-in', '-${Fmt.money(credit)}', color: goodColor(context)),
      const Divider(height: Gap.xl),
      InfoRow('Total', Fmt.money(total), style: context.text.titleLarge),
    ],
  );
}

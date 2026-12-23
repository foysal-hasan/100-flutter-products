import 'package:plantora/core/core.dart';

/// Price breakdown shared by the cart, checkout and order pages.
class SummaryRows extends StatelessWidget {
  const SummaryRows({
    super.key,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.total,
    this.totalLabel = 'Total',
  });

  final double subtotal;
  final double discount;
  final double shipping;
  final double total;
  final String totalLabel;

  @override
  Widget build(BuildContext context) => Column(
    spacing: Gap.sm,
    children: [
      _Row('Subtotal', Fmt.money(subtotal)),
      if (discount > 0) _Row('Discount', '-${Fmt.money(discount)}'),
      _Row('Delivery', shipping == 0 ? 'Free' : Fmt.money(shipping)),
      const Divider(height: Gap.lg),
      _Row(totalLabel, Fmt.money(total), style: context.text.titleLarge),
    ],
  );
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.style});

  final String label;
  final String value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label, style: style ?? context.text.bodyMedium)),
      Text(value, style: style ?? context.text.titleSmall),
    ],
  );
}

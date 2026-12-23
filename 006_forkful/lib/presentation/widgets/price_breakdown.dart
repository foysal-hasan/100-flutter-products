import 'package:forkful/core/core.dart';

import '../formatting.dart';

/// Itemised costs. Zero lines are hidden except delivery, which reads "Free".
class PriceBreakdown extends StatelessWidget {
  const PriceBreakdown({
    super.key,
    required this.subtotal,
    required this.delivery,
    required this.service,
    required this.discount,
    required this.tip,
    required this.total,
    this.pickup = false,
    this.refunded = 0,
  });

  final int subtotal;
  final int delivery;
  final int service;
  final int discount;
  final int tip;
  final int total;
  final bool pickup;
  final int refunded;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 9,
    children: [
      _Row('Subtotal', usd(subtotal)),
      if (!pickup) _Row('Delivery', delivery == 0 ? 'Free' : usd(delivery)),
      _Row('Service fee', usd(service)),
      if (discount > 0)
        _Row('Discount', '-${usd(discount)}', color: context.colors.primary),
      if (tip > 0) _Row('Rider tip', usd(tip)),
      const Divider(height: 9),
      _Row('Total', usd(total), strong: true),
      if (refunded > 0)
        _Row('Refunded', '-${usd(refunded)}', color: context.colors.primary),
    ],
  );
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.color, this.strong = false});

  final String label;
  final String value;
  final Color? color;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong
        ? context.text.titleMedium
        : context.text.bodyMedium?.copyWith(
            color: color ?? context.colors.onSurfaceVariant,
          );
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(
          value,
          style: strong
              ? style
              : style?.copyWith(
                  color: color ?? context.colors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
        ),
      ],
    );
  }
}

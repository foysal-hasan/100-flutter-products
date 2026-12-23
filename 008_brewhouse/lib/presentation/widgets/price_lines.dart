import 'package:brewhouse/core/core.dart';

import '../formatting.dart';

class PriceLines extends StatelessWidget {
  const PriceLines({
    super.key,
    required this.subtotal,
    required this.rewardDiscount,
    required this.passDiscount,
  });

  final int subtotal;
  final int rewardDiscount;
  final int passDiscount;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 8,
    children: [
      for (final (label, amount) in [
        ('Subtotal', subtotal),
        if (passDiscount > 0) ('Coffee pass', -passDiscount),
        if (rewardDiscount > 0) ('Free drink', -rewardDiscount),
      ])
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
            Text(
              amount < 0 ? '-${usd(-amount)}' : usd(amount),
              style: context.text.titleSmall?.copyWith(
                color: amount < 0 ? context.colors.primary : null,
              ),
            ),
          ],
        ),
      const Divider(height: 8),
      Row(
        children: [
          Expanded(child: Text('Total', style: context.text.titleMedium)),
          Text(
            usd(subtotal - rewardDiscount - passDiscount),
            style: context.text.titleLarge,
          ),
        ],
      ),
    ],
  );
}

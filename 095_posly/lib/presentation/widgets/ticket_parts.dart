import 'package:posly/core/core.dart';

import '../../domain/sale.dart';
import '../../domain/ticket.dart';
import '../cubits/preferences_cubit.dart';

Color itemColor(String category) => switch (category) {
  'Coffee' => const Color(0xFF92400E),
  'Tea' => const Color(0xFF047857),
  'Bakery' => const Color(0xFFC2410C),
  'Lunch' => const Color(0xFF1D4ED8),
  _ => const Color(0xFF64748B),
};

IconData itemIcon(String category) => switch (category) {
  'Coffee' => Icons.coffee_rounded,
  'Tea' => Icons.emoji_food_beverage_rounded,
  'Bakery' => Icons.bakery_dining_rounded,
  'Lunch' => Icons.lunch_dining_rounded,
  _ => Icons.sell_rounded,
};

class AmountRow extends StatelessWidget {
  const AmountRow(
    this.label,
    this.value, {
    super.key,
    this.strong = false,
    this.color,
  });

  final String label;
  final String value;
  final bool strong;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = (strong ? context.text.titleLarge : context.text.bodyLarge)
        ?.copyWith(color: color);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

String formatPercent(double value) =>
    '$value%'.replaceAll(RegExp(r'\.0%$'), '%');

class TicketTotals extends StatelessWidget {
  const TicketTotals(this.ticket, {super.key, this.color});

  final Ticket ticket;
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      AmountRow('Subtotal', context.money(ticket.subtotalCents), color: color),
      if (ticket.discountCents > 0)
        AmountRow(
          'Discount ${ticket.discountPercent}%',
          '−${context.money(ticket.discountCents)}',
          color: color,
        ),
      if (ticket.rewardDiscountCents > 0)
        AmountRow(
          'Loyalty reward',
          '−${context.money(ticket.rewardDiscountCents)}',
          color: color,
        ),
      AmountRow(
        'Tax ${formatPercent(ticket.taxPercent)}',
        context.money(ticket.taxCents),
        color: color,
      ),
      AmountRow(
        'Total',
        context.money(ticket.totalCents),
        strong: true,
        color: color,
      ),
    ],
  );
}

/// How a sale was paid, for lists.
String paymentLabel(Sale sale) => sale.payments.isEmpty
    ? 'Free'
    : sale.payments.map((p) => p.method.label).toSet().join(' + ');

import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import 'office_view.dart';

/// Itemised quote; empty lines are left out.
class PriceLines extends StatelessWidget {
  const PriceLines({super.key, required this.quote, required this.tier});

  final Quote quote;
  final Tier tier;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      spacing: 10,
      children: [
        _Line('Tickets', quote.ticketCents),
        if (quote.premiumCents > 0) _Line('Premium seats', quote.premiumCents),
        if (quote.snackCents > 0) _Line('Snacks', quote.snackCents),
        _Line(
          tier.waivesFees ? 'Booking fee, waived for Gold' : 'Booking fee',
          quote.feeCents,
        ),
        if (quote.discountCents > 0) _Line('Discount', -quote.discountCents),
        const Divider(),
        _Line('Total', quote.totalCents, isTotal: true),
      ],
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.cents, {this.isTotal = false});

  final String label;
  final int cents;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    final style = (isTotal ? context.text.titleLarge : context.text.bodyLarge)
        ?.copyWith(color: cents < 0 ? context.amber : null);
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(Fmt.money(cents / 100), style: style),
      ],
    );
  }
}

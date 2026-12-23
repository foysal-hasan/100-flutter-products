import 'package:campnest/core/core.dart';

import '../../domain/stay.dart';
import 'bits.dart';

class PriceCard extends StatelessWidget {
  const PriceCard({super.key, required this.quote, required this.nights});

  final StayQuote quote;
  final int nights;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      children: [
        InfoRow('$nights night${nights == 1 ? '' : 's'}', cents(quote.nights)),
        for (final (label, amount) in [
          ('Extra guests', quote.guests),
          ('Pets', quote.pets),
          ('Extras', quote.extras),
        ])
          if (amount > 0) InfoRow(label, cents(amount)),
        if (quote.discount > 0)
          InfoRow(
            'Week discount, 10%',
            '-${cents(quote.discount)}',
            color: context.colors.tertiary,
          ),
        const Divider(height: 20),
        InfoRow('Total', cents(quote.total), strong: true),
      ],
    ),
  );
}

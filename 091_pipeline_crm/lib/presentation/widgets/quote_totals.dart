import 'package:pipeline_crm/core/core.dart';

import '../../domain/quote.dart';
import '../cubits/preferences_cubit.dart';
import 'deal_card.dart';
import 'deal_overview.dart';

class QuoteTotals extends StatelessWidget {
  const QuoteTotals(this.quote, {super.key});

  final Quote quote;

  static String _percent(double value) =>
      '$value%'.replaceAll(RegExp(r'\.0%$'), '%');

  @override
  Widget build(BuildContext context) => RowGroup(
    children: [
      DetailRow('Subtotal', context.cents(quote.subtotalCents)),
      if (quote.discount > 0)
        DetailRow(
          'Discount ${_percent(quote.discount)}',
          '−${context.cents(quote.discountCents)}',
        ),
      if (quote.tax > 0)
        DetailRow('Tax ${_percent(quote.tax)}', context.cents(quote.taxCents)),
      DetailRow('Total', context.cents(quote.totalCents), strong: true),
    ],
  );
}

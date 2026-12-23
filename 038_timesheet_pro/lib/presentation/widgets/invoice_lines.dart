import 'package:timesheet_pro/core/core.dart';

import '../../domain/invoice.dart';
import '../work_context.dart';

/// Line items and totals of an invoice.
class InvoiceLines extends StatelessWidget {
  const InvoiceLines({super.key, required this.invoice});

  final Invoice invoice;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      children: [
        for (final line in invoice.lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(line.label, style: context.text.titleSmall),
                      Text(
                        line.seconds == 0
                            ? 'Expense'
                            : '${line.hours.toStringAsFixed(2)} h at '
                                  '${context.money(line.rateCents)}',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(context.money(line.cents), style: context.text.titleSmall),
              ],
            ),
          ),
        const Divider(height: 8),
        const SizedBox(height: 8),
        _Total('Subtotal', invoice.subtotalCents),
        _Total(
          'Tax ${Fmt.number(invoice.taxPercent, decimals: invoice.taxPercent % 1 == 0 ? 0 : 1)}%',
          invoice.taxCents,
        ),
        _Total('Total', invoice.totalCents, strong: true),
      ],
    ),
  );
}

class _Total extends StatelessWidget {
  const _Total(this.label, this.cents, {this.strong = false});

  final String label;
  final int cents;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong ? context.text.titleLarge : context.text.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(context.money(cents), style: style),
        ],
      ),
    );
  }
}

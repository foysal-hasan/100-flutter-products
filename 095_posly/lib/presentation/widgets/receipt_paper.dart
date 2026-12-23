import 'package:posly/core/core.dart';

import '../../domain/customer.dart';
import '../../domain/sale.dart';
import '../cubits/preferences_cubit.dart';
import 'ticket_parts.dart';

/// Receipt on white paper with torn edges, readable in both themes.
class ReceiptPaper extends StatelessWidget {
  const ReceiptPaper(this.sale, {super.key});

  final Sale sale;

  static const _ink = Color(0xFF1F2937);

  @override
  Widget build(BuildContext context) {
    final preferences = context.watch<PreferencesCubit>().state;
    final customer = context.watch<CollectionCubit<Customer>>().byId(
      sale.ticket.customerId ?? '',
    );
    TextStyle? style(TextStyle? base) => base?.copyWith(color: _ink);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.colors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
      ),
      child: ClipPath(
        clipper: const _TornEdge(),
        child: ColoredBox(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 30, 20, 34),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  preferences.shopName,
                  textAlign: TextAlign.center,
                  style: style(context.text.titleLarge),
                ),
                const SizedBox(height: 4),
                Text(
                  'Receipt ${sale.number}\n${Fmt.date(sale.date)}, ${Fmt.time(sale.date)}, ${sale.staff}',
                  textAlign: TextAlign.center,
                  style: style(context.text.bodyMedium),
                ),
                const _Dashes(),
                for (final line in sale.ticket.lines) ...[
                  AmountRow(
                    '${line.quantity} × ${line.name}',
                    context.money(line.totalCents),
                    color: _ink,
                  ),
                  if (line.details.isNotEmpty)
                    Text(
                      line.details,
                      style: context.text.bodySmall?.copyWith(
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                ],
                const _Dashes(),
                TicketTotals(sale.ticket, color: _ink),
                const _Dashes(),
                for (final p in sale.payments) ...[
                  AmountRow(
                    p.method.label,
                    context.money(p.tenderedCents),
                    color: _ink,
                  ),
                  if (p.tipCents > 0)
                    AmountRow('Tip', context.money(p.tipCents), color: _ink),
                ],
                if (sale.changeCents > 0)
                  AmountRow(
                    'Change',
                    context.money(sale.changeCents),
                    strong: true,
                    color: _ink,
                  ),
                for (final r in sale.refunds)
                  AmountRow(
                    'Refund, ${r.method.label.toLowerCase()}',
                    '−${context.money(r.cents)}',
                    color: const Color(0xFFB91C1C),
                  ),
                if (customer != null) ...[
                  const _Dashes(),
                  Text(
                    '${customer.name}: +${sale.ticket.earnedPoints} points',
                    textAlign: TextAlign.center,
                    style: style(context.text.bodyMedium),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  preferences.receiptFooter,
                  textAlign: TextAlign.center,
                  style: style(context.text.titleSmall),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dashes extends StatelessWidget {
  const _Dashes();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: LayoutBuilder(
      builder: (_, box) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < box.maxWidth ~/ 9; i++)
            Container(width: 5, height: 1.5, color: const Color(0xFFCBD5E1)),
        ],
      ),
    ),
  );
}

class _TornEdge extends CustomClipper<Path> {
  const _TornEdge();

  @override
  Path getClip(Size size) {
    const tooth = 8.0;
    final count = (size.width / (tooth * 2)).round();
    final step = size.width / count;
    final path = Path()..moveTo(0, tooth);
    for (var i = 0; i < count; i++) {
      path
        ..lineTo(step * (i + 0.5), 0)
        ..lineTo(step * (i + 1), tooth);
    }
    path.lineTo(size.width, size.height - tooth);
    for (var i = count; i > 0; i--) {
      path
        ..lineTo(step * (i - 0.5), size.height)
        ..lineTo(step * (i - 1), size.height - tooth);
    }
    return path..close();
  }

  @override
  bool shouldReclip(_TornEdge old) => false;
}

import 'package:posly/core/core.dart';

import '../../domain/customer.dart';
import '../../domain/sale.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';
import '../widgets/receipt_paper.dart';
import 'customer_page.dart';
import 'refund_page.dart';

class SalePage extends StatelessWidget {
  const SalePage({super.key, required this.saleId});

  final String saleId;

  @override
  Widget build(BuildContext context) {
    final sale = context.watch<CollectionCubit<Sale>>().byId(saleId);
    if (sale == null) return Scaffold(appBar: AppBar());
    final customer = context.watch<CollectionCubit<Customer>>().byId(
      sale.ticket.customerId ?? '',
    );
    final isManager = context.role.isManager;
    final canRefund = sale.netCents > 0;
    return Scaffold(
      appBar: AppBar(title: Text('Sale ${sale.number}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: ReceiptPaper(sale),
            ),
          ),
          if (customer != null) ...[
            const SectionHeader('Customer'),
            RowGroup(
              children: [
                InfoTile(
                  leading: Avatar(customer.name, size: 38),
                  title: customer.name,
                  subtitle: '${customer.points} points',
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      context.push<void>(CustomerPage(customerId: customer.id)),
                ),
              ],
            ),
          ],
          if (sale.refunds.isNotEmpty) ...[
            const SectionHeader('Refunds'),
            RowGroup(
              children: [
                for (final r in sale.refunds)
                  InfoTile(
                    leading: const IconTile(
                      Icons.undo_rounded,
                      color: Color(0xFFDC2626),
                    ),
                    title: r.reason,
                    subtitle:
                        '${r.staff}, ${Fmt.dayMonth(r.at)} ${Fmt.time(r.at)}, ${r.method.label.toLowerCase()}',
                    trailing: Text(
                      '−${context.money(r.cents)}',
                      style: context.text.titleSmall,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
      bottomNavigationBar: canRefund
          ? BottomBar(
              child: isManager
                  ? OutlinedButton(
                      onPressed: () =>
                          context.push<void>(RefundPage(sale: sale)),
                      child: const Text('Refund'),
                    )
                  : const Muted('Only managers can refund.', center: true),
            )
          : null,
    );
  }
}

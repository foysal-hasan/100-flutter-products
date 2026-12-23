import 'package:timesheet_pro/core/core.dart';

import '../../domain/invoice.dart';
import '../../domain/project.dart';
import '../pages/invoice_page.dart';
import '../work_context.dart';

class InvoiceTile extends StatelessWidget {
  const InvoiceTile(this.invoice, {super.key});

  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    final status = invoice.status(DateTime.now());
    final client = context.find<Client>(invoice.clientId);
    return ListTile(
      title: Text(client?.name ?? 'Removed client'),
      subtitle: Text(
        '${invoice.reference} · ${switch (status) {
          InvoiceStatus.paid => 'paid ${Fmt.dayMonth(invoice.paidOn ?? invoice.due)}',
          InvoiceStatus.draft => 'created ${Fmt.dayMonth(invoice.issued)}',
          _ => 'due ${Fmt.dayMonth(invoice.due)}',
        }}',
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 4,
        children: [
          Text(
            context.money(invoice.totalCents),
            style: context.text.titleSmall,
          ),
          Pill(status.label, color: statusColors[status]),
        ],
      ),
      onTap: () => context.push<void>(InvoicePage(invoiceId: invoice.id)),
    );
  }
}

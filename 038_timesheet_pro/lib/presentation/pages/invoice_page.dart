import 'package:timesheet_pro/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/invoice.dart';
import '../../domain/project.dart';
import '../cubits/prefs_cubit.dart';
import '../invoice_actions.dart';
import '../widgets/invoice_lines.dart';
import '../work_context.dart';
import 'client_page.dart';

class InvoicePage extends StatelessWidget {
  const InvoicePage({super.key, required this.invoiceId});

  final String invoiceId;

  Future<void> _void(BuildContext context, Invoice invoice) async {
    final ok = await context.confirm(
      title: 'Void ${invoice.reference}?',
      message: 'Its time and expenses become unbilled again.',
      action: 'Void',
    );
    if (!ok || !context.mounted) return;
    final done = voidInvoice(context, invoice);
    context.pop();
    await done;
  }

  Future<void> _copy(
    BuildContext context,
    Invoice invoice,
    Client? client,
  ) async {
    final currency = context.read<PrefsCubit>().state.currency;
    String money(int cents) => formatMoney(cents, currency);
    final text = [
      'Invoice ${invoice.reference}',
      'To: ${client?.name ?? ''}',
      'Issued ${Fmt.date(invoice.issued)}, due ${Fmt.date(invoice.due)}',
      '',
      for (final l in invoice.lines)
        l.seconds == 0
            ? '${l.label}: ${money(l.cents)}'
            : '${l.label}: ${l.hours.toStringAsFixed(2)} h x '
                  '${money(l.rateCents)} = ${money(l.cents)}',
      '',
      'Subtotal: ${money(invoice.subtotalCents)}',
      'Tax: ${money(invoice.taxCents)}',
      'Total: ${money(invoice.totalCents)}',
      if (invoice.note.isNotEmpty) '\n${invoice.note}',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) context.toast('Invoice copied, ready to paste');
  }

  void _advance(BuildContext context, Invoice invoice) {
    final cubit = context.read<CollectionCubit<Invoice>>();
    final isDraft = invoice.stage == InvoiceStage.draft;
    cubit.update(
      isDraft
          ? invoice.copyWith(stage: InvoiceStage.sent)
          : invoice.copyWith(stage: InvoiceStage.paid, paidOn: DateTime.now()),
    );
    context.undoable(
      isDraft ? 'Marked as sent' : 'Marked as paid',
      () => cubit.update(invoice),
    );
  }

  @override
  Widget build(BuildContext context) {
    final invoice = context.find<Invoice>(invoiceId);
    if (invoice == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'This invoice was voided',
        ),
      );
    }
    final client = context.find<Client>(invoice.clientId);
    final status = invoice.status(DateTime.now());
    final daysLate = DateTime.now().difference(invoice.due).inDays;
    return Scaffold(
      appBar: AppBar(
        title: Text(invoice.reference),
        actions: [
          IconButton(
            tooltip: 'Copy invoice',
            onPressed: () => _copy(context, invoice, client),
            icon: const Icon(Icons.copy_rounded),
          ),
          if (invoice.stage != InvoiceStage.paid)
            IconButton(
              tooltip: 'Void invoice',
              onPressed: () => _void(context, invoice),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      bottomNavigationBar: invoice.stage == InvoiceStage.paid
          ? null
          : SafeArea(
              minimum: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: () => _advance(context, invoice),
                child: Text(
                  invoice.stage == InvoiceStage.draft
                      ? 'Mark as sent'
                      : 'Mark as paid',
                ),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: statusColors[status]!.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          context.money(invoice.totalCents),
                          style: context.text.headlineLarge,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Pill(status.label, color: statusColors[status]),
                  ],
                ),
                const SizedBox(height: 4),
                Text(switch (status) {
                  InvoiceStatus.paid =>
                    'Paid on ${Fmt.date(invoice.paidOn ?? invoice.due)}',
                  InvoiceStatus.overdue =>
                    'Due ${Fmt.date(invoice.due)}, '
                        '${countLabel(daysLate, 'day')} late',
                  _ =>
                    'Issued ${Fmt.date(invoice.issued)}, '
                        'due ${Fmt.date(invoice.due)}',
                }, style: context.text.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (client != null)
            AppCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: Avatar(client.name, size: 40),
                title: Text(client.name),
                subtitle: Text(
                  [
                    if (client.contact.isNotEmpty) client.contact,
                    if (client.address.isNotEmpty) client.address,
                  ].join('\n'),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    context.push<void>(ClientPage(clientId: client.id)),
              ),
            ),
          const SizedBox(height: 14),
          InvoiceLines(invoice: invoice),
          if (invoice.note.isNotEmpty) ...[
            const SectionHeader('Note'),
            Text(invoice.note, style: context.text.bodyLarge),
          ],
        ],
      ),
    );
  }
}

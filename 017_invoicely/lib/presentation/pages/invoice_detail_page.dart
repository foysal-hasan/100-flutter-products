import 'package:invoicely/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/estimate.dart';
import '../../domain/invoice.dart';
import '../../domain/work.dart';
import '../books.dart';
import '../widgets/document_paper.dart';
import '../widgets/document_tiles.dart';
import '../widgets/event_tile.dart';
import '../widgets/kit.dart';
import '../widgets/payment_form.dart';
import '../widgets/reminder_sheet.dart';
import 'client_detail_page.dart';
import 'estimate_detail_page.dart';
import 'invoice_edit_page.dart';

enum _Action { duplicate, voidInvoice, delete }

class InvoiceDetailPage extends StatelessWidget {
  const InvoiceDetailPage({super.key, required this.id});

  final String id;

  void _duplicate(BuildContext context, Invoice invoice) {
    final copy = invoice.duplicate(
      id: newId(),
      number: context.nextInvoiceNumber(),
      on: DateTime.now(),
    );
    context.store<Invoice>().add(copy);
    context
      ..push<void>(InvoiceDetailPage(id: copy.id))
      ..toast('Copied to a new draft');
  }

  Future<void> _void(BuildContext context, Invoice invoice) async {
    if (!await context.confirm(
      title: 'Cancel this invoice?',
      message:
          'It keeps its number and stays in your records. Its work can be billed again.',
      action: 'Cancel invoice',
    )) {
      return;
    }
    if (!context.mounted) return;
    context
      ..releaseWork(invoice.id)
      ..store<Invoice>().update(invoice.cancel(DateTime.now()));
  }

  void _delete(BuildContext context, Invoice invoice) {
    final invoices = context.store<Invoice>();
    final time = context.store<TimeEntry>();
    final expenses = context.store<Expense>();
    final estimates = context.store<Estimate>();
    bool linked(String? invoiceId) => invoiceId == invoice.id;
    final oldTime = time.items.where((t) => linked(t.invoiceId)).toList();
    final oldCosts = expenses.items.where((e) => linked(e.invoiceId)).toList();
    final oldEstimates = estimates.items
        .where((e) => linked(e.invoiceId))
        .toList();
    context
      ..releaseWork(invoice.id)
      ..pop<void>();
    invoices.remove(invoice.id);
    context.undoable('Draft deleted', () {
      invoices.add(invoice);
      oldTime.forEach(time.update);
      oldCosts.forEach(expenses.update);
      oldEstimates.forEach(estimates.update);
    });
  }

  @override
  Widget build(BuildContext context) {
    final view = context
        .watchInvoices()
        .where((v) => v.invoice.id == id)
        .firstOrNull;
    if (view == null) return const GonePage(what: 'Invoice');
    final invoice = view.invoice;
    final business = context.business;
    final status = view.status;
    final tone = invoiceTone(context, status);
    return Scaffold(
      appBar: AppBar(
        title: Text(business.code(invoice.number)),
        actions: [
          if (view.canEdit)
            IconButton(
              tooltip: 'Edit invoice',
              onPressed: () =>
                  context.push<void>(InvoiceEditPage(existing: invoice)),
              icon: const Icon(Icons.edit_outlined),
            ),
          PopupMenuButton<_Action>(
            tooltip: 'More',
            onSelected: (action) => switch (action) {
              _Action.duplicate => _duplicate(context, invoice),
              _Action.voidInvoice => _void(context, invoice),
              _Action.delete => _delete(context, invoice),
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: _Action.duplicate,
                child: Text('Duplicate'),
              ),
              if (view.canVoid)
                const PopupMenuItem(
                  value: _Action.voidInvoice,
                  child: Text('Cancel invoice'),
                ),
              if (view.canDelete)
                const PopupMenuItem(
                  value: _Action.delete,
                  child: Text('Delete draft'),
                ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: _ActionBar.isNeeded(view)
          ? _ActionBar(view: view)
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Row(
            children: [
              Pill(status.label, color: tone),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  dueText(view),
                  style: context.text.titleSmall?.copyWith(color: tone),
                ),
              ),
              if (status == InvoiceStatus.partial)
                Text(
                  '${Fmt.percent(view.paid / view.total)} paid',
                  style: context.text.bodyMedium,
                ),
            ],
          ),
          if (status == InvoiceStatus.partial) ...[
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: view.paid / view.total,
              minHeight: 6,
              borderRadius: BorderRadius.circular(6),
              color: context.colors.tertiary,
              backgroundColor: context.colors.tertiary.withValues(alpha: 0.15),
            ),
          ],
          const SizedBox(height: 14),
          DocumentPaper(
            kind: 'Invoice',
            code: business.code(invoice.number),
            clientId: invoice.clientId,
            totals: invoice.totals,
            dates: [
              ('Issued', Fmt.date(invoice.issued)),
              ('Due', Fmt.date(invoice.due)),
            ],
            stamp: switch (status) {
              InvoiceStatus.paid => 'Paid',
              InvoiceStatus.voided => 'Void',
              _ => null,
            },
            stampColor: status == InvoiceStatus.voided
                ? context.colors.error
                : null,
            closing: view.paid > 0
                ? [('Paid', -view.paid), ('Balance due', view.balance)]
                : const [],
            note: invoice.note,
            footer: 'Pay to: ${business.payTo}',
          ),
          const SizedBox(height: 14),
          ListCard(
            children: [
              InfoRow(
                label: 'Client',
                value: context.companyOf(invoice.clientId),
                onTap: context.watchClient(invoice.clientId) == null
                    ? null
                    : () => context.push<void>(
                        ClientDetailPage(id: invoice.clientId),
                      ),
              ),
              if (invoice.estimateId case final estimateId?)
                InfoRow(
                  label: 'Agreed in',
                  value: 'Estimate',
                  onTap: () =>
                      context.push<void>(EstimateDetailPage(id: estimateId)),
                ),
              if (view.daysToPay case final days?)
                InfoRow(label: 'Paid within', value: '$days days'),
            ],
          ),
          if (view.payments.isNotEmpty) ...[
            const SectionHeader('Payments'),
            ListCard(
              children: [
                for (final p in view.payments.reversed) _PaymentRow(payment: p),
              ],
            ),
          ],
          const SectionHeader('History'),
          ListCard(
            indent: 68,
            children: [
              for (final event in invoiceEvents(view))
                EventTile(event: event, linked: false),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.payment});

  final Payment payment;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.only(left: 16, right: 6),
    title: Text(context.money(payment.amount)),
    titleTextStyle: context.text.titleSmall,
    subtitle: Text(
      [
        payment.method.label,
        Fmt.date(payment.date),
        if (payment.reference.isNotEmpty) payment.reference,
      ].join(' · '),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    ),
    trailing: IconButton(
      tooltip: 'Remove payment',
      onPressed: () => context.removeWithUndo(payment, 'Payment removed'),
      icon: const Icon(Icons.delete_outline_rounded, size: 20),
    ),
  );
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.view});

  final InvoiceView view;

  static bool isNeeded(InvoiceView view) =>
      view.invoice.isDraft || view.status.isOpen;

  @override
  Widget build(BuildContext context) {
    final invoice = view.invoice;
    if (invoice.isDraft) {
      return BottomBar(
        child: FilledButton.icon(
          onPressed: () {
            context.store<Invoice>().update(invoice.send(DateTime.now()));
            context.toast('Marked as sent, due date set');
          },
          icon: const Icon(Icons.send_rounded, size: 20),
          label: const Text('Mark as sent'),
        ),
      );
    }
    return BottomBar(
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: view.canRemind
                  ? () => context.sheet<void>((_) => ReminderSheet(view: view))
                  : null,
              child: Text(view.canRemind ? 'Remind' : 'Reminded today'),
            ),
          ),
          Expanded(
            child: FilledButton(
              onPressed: () =>
                  context.sheet<void>((_) => PaymentForm(view: view)),
              child: const Text('Add payment'),
            ),
          ),
        ],
      ),
    );
  }
}

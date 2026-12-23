import 'package:invoicely/core/core.dart';

import '../../domain/client.dart';
import '../../domain/estimate.dart';
import '../../domain/invoice.dart';
import '../books.dart';
import '../widgets/document_paper.dart';
import '../widgets/document_tiles.dart';
import '../widgets/kit.dart';
import 'client_detail_page.dart';
import 'estimate_edit_page.dart';
import 'invoice_detail_page.dart';

class EstimateDetailPage extends StatelessWidget {
  const EstimateDetailPage({super.key, required this.id});

  final String id;

  void _invoice(BuildContext context, Estimate estimate) {
    final client = context.store<Client>().byId(estimate.clientId);
    final invoice = estimate.toInvoice(
      id: newId(),
      number: context.nextInvoiceNumber(),
      termDays: client?.termDays ?? 14,
      on: DateTime.now(),
    );
    context.store<Invoice>().add(invoice);
    context.store<Estimate>().update(estimate.copyWith(invoiceId: invoice.id));
    context.push<void>(InvoiceDetailPage(id: invoice.id));
  }

  @override
  Widget build(BuildContext context) {
    final estimate = context
        .watchAll<Estimate>()
        .where((e) => e.id == id)
        .firstOrNull;
    if (estimate == null) return const GonePage(what: 'Estimate');
    final now = DateTime.now();
    final status = estimate.statusOn(now);
    final code = context.business.estimateCode(estimate.number);
    final canEdit =
        status == EstimateStatus.draft || status == EstimateStatus.sent;
    return Scaffold(
      appBar: AppBar(
        title: Text(code),
        actions: [
          if (canEdit)
            IconButton(
              tooltip: 'Edit estimate',
              onPressed: () =>
                  context.push<void>(EstimateEditPage(existing: estimate)),
              icon: const Icon(Icons.edit_outlined),
            ),
          if (estimate.invoiceId == null)
            IconButton(
              tooltip: 'Delete estimate',
              onPressed: () => context
                ..pop<void>()
                ..removeWithUndo(estimate, 'Estimate deleted'),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          const SizedBox(width: 4),
        ],
      ),
      bottomNavigationBar: _bar(context, estimate, status),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Text(estimate.title, style: context.text.headlineSmall),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Pill(status.label, color: estimateTone(context, status)),
          ),
          const SizedBox(height: 14),
          DocumentPaper(
            kind: 'Estimate',
            code: code,
            clientId: estimate.clientId,
            totals: estimate.totals,
            dates: [
              ('Issued', Fmt.date(estimate.issued)),
              ('Valid until', Fmt.date(estimate.validUntil)),
            ],
            note: estimate.note,
          ),
          const SizedBox(height: 14),
          ListCard(
            children: [
              InfoRow(
                label: 'Client',
                value: context.companyOf(estimate.clientId),
                onTap: context.watchClient(estimate.clientId) == null
                    ? null
                    : () => context.push<void>(
                        ClientDetailPage(id: estimate.clientId),
                      ),
              ),
              if (estimate.answeredOn case final on?)
                InfoRow(label: 'Answered', value: Fmt.date(on)),
              if (estimate.invoiceId case final invoiceId?)
                InfoRow(
                  label: 'Billed with',
                  value: 'Invoice',
                  onTap: () =>
                      context.push<void>(InvoiceDetailPage(id: invoiceId)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget? _bar(BuildContext context, Estimate estimate, EstimateStatus status) {
    final cubit = context.store<Estimate>();
    void answer(EstimateStatus value) => cubit.update(
      estimate.copyWith(answer: value, answeredOn: DateTime.now()),
    );
    return switch (status) {
      EstimateStatus.draft => BottomBar(
        child: FilledButton(
          onPressed: () =>
              cubit.update(estimate.copyWith(answer: EstimateStatus.sent)),
          child: const Text('Mark as sent'),
        ),
      ),
      EstimateStatus.sent => BottomBar(
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => answer(EstimateStatus.declined),
                child: const Text('Declined'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: () => answer(EstimateStatus.accepted),
                child: const Text('Accepted'),
              ),
            ),
          ],
        ),
      ),
      EstimateStatus.expired => BottomBar(
        child: FilledButton(
          onPressed: () {
            cubit.update(
              estimate.copyWith(
                validUntil: DateTime.now().dateOnly.add(
                  const Duration(days: 14),
                ),
              ),
            );
            context.toast('Extended by two weeks');
          },
          child: const Text('Extend by two weeks'),
        ),
      ),
      EstimateStatus.accepted => BottomBar(
        child: FilledButton(
          onPressed: () => _invoice(context, estimate),
          child: const Text('Create invoice'),
        ),
      ),
      EstimateStatus.declined || EstimateStatus.invoiced => null,
    };
  }
}

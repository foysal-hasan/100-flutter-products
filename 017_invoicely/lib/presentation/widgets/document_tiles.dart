import 'package:invoicely/core/core.dart';

import '../../domain/estimate.dart';
import '../../domain/invoice.dart';
import '../books.dart';
import '../pages/estimate_detail_page.dart';
import '../pages/invoice_detail_page.dart';

Color invoiceTone(BuildContext context, InvoiceStatus status) =>
    switch (status) {
      InvoiceStatus.draft ||
      InvoiceStatus.voided => context.colors.onSurfaceVariant,
      InvoiceStatus.sent => context.colors.primary,
      InvoiceStatus.partial => const Color(0xFFB45309),
      InvoiceStatus.overdue => context.colors.error,
      InvoiceStatus.paid => context.colors.tertiary,
    };

Color estimateTone(BuildContext context, EstimateStatus status) =>
    switch (status) {
      EstimateStatus.draft ||
      EstimateStatus.declined => context.colors.onSurfaceVariant,
      EstimateStatus.sent => context.colors.primary,
      EstimateStatus.expired => context.colors.error,
      EstimateStatus.accepted ||
      EstimateStatus.invoiced => context.colors.tertiary,
    };

/// "Due in 5 days", "12 days late" and so on.
String dueText(InvoiceView view) {
  final invoice = view.invoice;
  final late = view.daysLate;
  return switch (view.status) {
    InvoiceStatus.draft => 'Not sent yet',
    InvoiceStatus.voided => 'Cancelled',
    InvoiceStatus.paid => 'Paid ${Fmt.dayMonth(view.settledOn!)}',
    _ when late == 0 => 'Due today',
    _ when late == 1 => '1 day late',
    _ when late > 0 => '$late days late',
    _ when late == -1 => 'Due tomorrow',
    _ when late > -15 => 'Due in ${-late} days',
    _ => 'Due ${Fmt.dayMonth(invoice.due)}',
  };
}

class InvoiceTile extends StatelessWidget {
  const InvoiceTile({super.key, required this.view, this.showClient = true});

  final InvoiceView view;
  final bool showClient;

  @override
  Widget build(BuildContext context) {
    final code = context.business.code(view.invoice.number);
    final tone = invoiceTone(context, view.status);
    return DocumentTile(
      title: showClient ? context.companyOf(view.invoice.clientId) : code,
      subtitle: showClient ? '$code · ${dueText(view)}' : dueText(view),
      amount: view.status == InvoiceStatus.partial
          ? '${context.money(view.balance)} left'
          : context.money(view.total),
      status: view.status.label,
      tone: tone,
      onTap: () => context.push<void>(InvoiceDetailPage(id: view.invoice.id)),
    );
  }
}

class EstimateTile extends StatelessWidget {
  const EstimateTile({super.key, required this.estimate});

  final Estimate estimate;

  @override
  Widget build(BuildContext context) {
    final status = estimate.statusOn(DateTime.now());
    return DocumentTile(
      title: estimate.title,
      subtitle:
          '${context.companyOf(estimate.clientId)} · ${context.business.estimateCode(estimate.number)}',
      amount: context.money(estimate.totals.total),
      status: status.label,
      tone: estimateTone(context, status),
      onTap: () => context.push<void>(EstimateDetailPage(id: estimate.id)),
    );
  }
}

/// List row with a coloured spine that repeats the status.
class DocumentTile extends StatelessWidget {
  const DocumentTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.status,
    required this.tone,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String amount;
  final String status;
  final Color tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 4,
            height: 38,
            decoration: BoxDecoration(
              color: tone,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 5,
            children: [
              Text(amount, style: context.text.titleSmall),
              Pill(status, color: tone),
            ],
          ),
        ],
      ),
    ),
  );
}

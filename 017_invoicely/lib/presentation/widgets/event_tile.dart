import 'package:invoicely/core/core.dart';

import '../../domain/activity.dart';
import '../books.dart';
import '../pages/estimate_detail_page.dart';
import '../pages/invoice_detail_page.dart';
import 'kit.dart';

class EventTile extends StatelessWidget {
  const EventTile({super.key, required this.event, this.linked = true});

  final BillingEvent event;

  /// Whether tapping opens the document.
  final bool linked;

  @override
  Widget build(BuildContext context) {
    final amount = context.money(event.amount);
    final (icon, text, color) = switch (event.kind) {
      EventKind.created => (
        Icons.edit_note_rounded,
        'Draft for $amount',
        context.colors.onSurfaceVariant,
      ),
      EventKind.sent => (
        Icons.send_rounded,
        'Sent for $amount',
        context.colors.primary,
      ),
      EventKind.reminder => (
        Icons.notifications_active_outlined,
        'Reminder sent',
        const Color(0xFFB45309),
      ),
      EventKind.payment => (
        Icons.south_west_rounded,
        '$amount received',
        context.colors.tertiary,
      ),
      EventKind.overdue => (
        Icons.schedule_rounded,
        'Became overdue',
        context.colors.error,
      ),
      EventKind.voided => (
        Icons.block_rounded,
        'Cancelled',
        context.colors.onSurfaceVariant,
      ),
      EventKind.accepted => (
        Icons.thumb_up_alt_outlined,
        'Estimate accepted for $amount',
        context.colors.tertiary,
      ),
    };
    final code = event.estimateId != null
        ? context.business.estimateCode(event.number)
        : context.business.code(event.number);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      leading: IconBadge(icon, color: color, size: 40),
      title: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
      titleTextStyle: context.text.titleSmall,
      subtitle: Text(
        linked ? '${context.companyOf(event.clientId)} · $code' : code,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(Fmt.dayMonth(event.date), style: context.text.bodySmall),
      onTap: !linked
          ? null
          : () => context.push<void>(
              event.estimateId != null
                  ? EstimateDetailPage(id: event.estimateId!)
                  : InvoiceDetailPage(id: event.invoiceId!),
            ),
    );
  }
}

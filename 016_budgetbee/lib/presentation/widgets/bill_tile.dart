import 'package:budgetbee/core/core.dart';

import '../../domain/bill.dart';
import '../../domain/envelope.dart';
import '../../domain/money.dart';
import '../budget_context.dart';
import '../pages/bill_detail_page.dart';
import 'envelope_visuals.dart';
import 'kit.dart';

/// "Due in 3 days", "Overdue by 1 day" and so on.
String dueLabel(Bill bill, DateTime now) {
  if (bill.paused) return 'Paused';
  final days = daysBetween(now, bill.nextDue);
  return switch (days) {
    0 => 'Due today',
    1 => 'Due tomorrow',
    -1 => 'Overdue by 1 day',
    < 0 => 'Overdue by ${-days} days',
    < 15 => 'Due in $days days',
    _ => 'Due ${Fmt.dayMonth(bill.nextDue)}',
  };
}

class BillTile extends StatelessWidget {
  const BillTile({super.key, required this.bill, required this.envelope});

  final Bill bill;
  final Envelope? envelope;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: IconBadge(iconFor(envelope), color: toneOf(context, envelope)),
      title: Text(bill.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      titleTextStyle: context.text.titleSmall,
      subtitle: Text(
        '${dueLabel(bill, now)} · ${bill.cadence.label.toLowerCase()}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.bodySmall?.copyWith(
          color: bill.isOverdue(now)
              ? context.colors.error
              : context.colors.onSurfaceVariant,
        ),
      ),
      trailing: Text(
        context.money(bill.amount),
        style: context.text.titleSmall,
      ),
      onTap: () => context.push<void>(BillDetailPage(id: bill.id)),
    );
  }
}

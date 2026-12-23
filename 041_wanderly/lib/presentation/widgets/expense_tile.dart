import 'package:wanderly/core/core.dart';

import '../../domain/expense.dart';
import '../../domain/trip.dart';
import '../pages/expense_form_page.dart';
import '../travel_context.dart';
import 'kinds.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({super.key, required this.expense, required this.trip});

  final Expense expense;
  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final isForeign = expense.currency != trip.currency;
    final payer = travellerName(trip, expense.paidBy);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Dismissible(
      key: ValueKey(expense.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => context.removeExpense(expense),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 12),
        child: Icon(Icons.delete_outline, color: context.colors.error),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: expense.isRepayment
            ? null
            : () => context.push<void>(
                ExpenseFormPage(tripId: trip.id, expense: expense),
              ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              KindBadge(
                icon: expense.isRepayment
                    ? Icons.handshake_outlined
                    : expense.category.icon,
                color: expense.isRepayment
                    ? const Color(0xFF8B5CF6)
                    : expense.category.color,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.isRepayment
                          ? '$payer paid ${travellerName(trip, expense.sharedBy.first).replaceFirst('You', 'you')}'
                          : expense.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    Text(
                      expense.isRepayment
                          ? Fmt.dayMonth(expense.date)
                          : '${Fmt.dayMonth(expense.date)}, $payer paid',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    cents(expense.tripCents, trip.currency),
                    style: context.text.titleSmall,
                  ),
                  if (isForeign)
                    Text(cents(expense.cents, expense.currency), style: muted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

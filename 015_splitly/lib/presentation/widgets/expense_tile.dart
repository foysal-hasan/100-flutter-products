import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import '../../domain/money.dart';
import '../../domain/people.dart';
import '../../domain/tab_book.dart';
import '../pages/expense_page.dart';
import '../pages/payment_page.dart';
import 'common.dart';

/// `Marco`, `You and Priya` or `3 people`.
String payersOf(Expense e, TabBook book) => switch (e.paidBy.keys.toList()) {
  [final one] => book.nameOf(one),
  [final a, final b] => '${book.nameOf(a)} and ${book.inlineNameOf(b)}',
  final all => '${all.length} people',
};

/// Expense with what it means for the user on the right.
class ExpenseTile extends StatelessWidget {
  const ExpenseTile(this.expense, {super.key, required this.book, this.detail});

  final Expense expense;
  final TabBook book;

  /// Replaces the payer line.
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final currency = book.group(expense.groupId)?.currency ?? Currency.usd;
    final impact = expense.impactOn(me);
    final isMine = expense.involves(me);
    return InkWell(
      onTap: () => context.push<void>(ExpensePage(expenseId: expense.id)),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            CategoryBadge(expense.category),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Muted(
                    detail ??
                        '${payersOf(expense, book)} paid '
                            '${currency.format(expense.total)}',
                  ),
                ],
              ),
            ),
            const SizedBox(width: Gap.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Muted(
                  !isMine
                      ? 'not involved'
                      : impact == 0
                      ? 'even'
                      : impact > 0
                      ? 'you get back'
                      : 'you owe',
                ),
                if (isMine && impact != 0)
                  Text(
                    currency.format(impact.abs()),
                    style: context.text.titleSmall?.copyWith(
                      color: balanceColor(context, impact),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentTile extends StatelessWidget {
  const PaymentTile(this.payment, {super.key, required this.book});

  final Payment payment;
  final TabBook book;

  @override
  Widget build(BuildContext context) {
    final currency = book.group(payment.groupId)?.currency ?? Currency.usd;
    return InkWell(
      onTap: () => context.push<void>(PaymentPage(paymentId: payment.id)),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: balanceColor(context, 1).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.handshake_outlined,
                size: 21,
                color: balanceColor(context, 1),
              ),
            ),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Text(
                '${book.nameOf(payment.from)} paid ${book.inlineNameOf(payment.to)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
            ),
            const SizedBox(width: Gap.sm),
            Text(
              currency.format(payment.cents),
              style: context.text.titleSmall,
            ),
          ],
        ),
      ),
    );
  }
}

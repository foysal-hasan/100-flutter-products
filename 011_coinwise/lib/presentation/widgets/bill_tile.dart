import 'package:coinwise/core/core.dart';

import '../../domain/books.dart';
import '../../domain/recurring.dart';
import '../books_context.dart';
import '../cubits/posting_cubit.dart';
import 'category_icon.dart';

String dueLabel(RecurringRule rule, DateTime now) {
  if (rule.isPaused) return 'Paused';
  final days = rule.daysUntilDue(now);
  return switch (days) {
    0 => 'Due today',
    1 => 'Due tomorrow',
    -1 => '1 day overdue',
    < 0 => '${-days} days overdue',
    < 14 => 'Due in $days days',
    _ => 'Due ${Fmt.dayMonth(rule.nextDue)}',
  };
}

/// Recurring rule row. Shows record and skip actions once it is due.
class BillTile extends StatelessWidget {
  const BillTile(this.rule, {super.key, required this.books, this.onTap});

  final RecurringRule rule;
  final Books books;
  final VoidCallback? onTap;

  Future<void> _handle(BuildContext context, {required bool record}) async {
    final cubit = context.read<PostingCubit>();
    final done = await (record ? cubit.post(rule) : cubit.skip(rule));
    if (!done || !context.mounted) return;
    context.undoable(
      record ? '${rule.title} recorded' : '${rule.title} skipped once',
      () => cubit.undo(rule),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = rule.daysUntilDue(now);
    final isDue = !rule.isPaused && days <= 0;
    final amount = context.watchPreferences().money(rule.amount);
    return AppCard(
      onTap: onTap,
      child: Column(
        children: [
          Row(
            children: [
              CategoryIcon(books.category(rule.categoryId), size: 38),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rule.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    Text(
                      '${dueLabel(rule, now)} · ${rule.frequency.label}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: isDue && days < 0
                            ? context.colors.error
                            : context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Gap.sm),
              if (rule.autoPost && !rule.isPaused)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Tooltip(
                    message: 'Recorded automatically',
                    child: Icon(
                      Icons.autorenew_rounded,
                      size: 16,
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              Text(
                rule.isIncome ? '+$amount' : amount,
                style: context.text.titleSmall?.copyWith(
                  color: rule.isIncome ? context.colors.primary : null,
                ),
              ),
            ],
          ),
          if (isDue && !rule.autoPost) ...[
            const SizedBox(height: Gap.md),
            Row(
              spacing: Gap.sm,
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 42),
                    ),
                    onPressed: () => _handle(context, record: false),
                    child: const Text('Skip once'),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                    ),
                    onPressed: () => _handle(context, record: true),
                    child: Text(rule.isIncome ? 'Received' : 'Mark paid'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

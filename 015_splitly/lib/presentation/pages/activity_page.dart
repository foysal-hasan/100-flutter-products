import 'package:splitly/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/group.dart';
import '../book_context.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/common.dart';
import 'expense_page.dart';
import 'payment_page.dart';

/// Number of entries since the feed was last opened, for the tab badge.
int unreadActivity(BuildContext context) {
  final seen = context.watch<ActivitySeenCubit>().state;
  return buildActivity(
    context.watchBook(),
  ).where((a) => a.date.isAfter(seen)).length;
}

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final seen = context.watch<ActivitySeenCubit>().state;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        actions: [
          TextButton(
            onPressed: unreadActivity(context) == 0
                ? null
                : context.read<ActivitySeenCubit>().markSeen,
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: CollectionView<Expense>(
        builder: (context, _) {
          final items = buildActivity(context.watchBook());
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.bolt_outlined,
              title: 'Quiet so far',
              message: 'Expenses, payments and comments appear here.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final item = items[i];
              final startsDay =
                  i == 0 || !items[i - 1].date.isSameDay(item.date);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (startsDay)
                    Padding(
                      padding: const EdgeInsets.only(top: 18, bottom: 2),
                      child: Text(
                        item.date.isSameDay(DateTime.now())
                            ? 'Today'
                            : Fmt.weekday(item.date),
                        style: context.text.labelLarge?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  _ActivityTile(item, isNew: item.date.isAfter(seen)),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile(this.item, {required this.isNew});

  final Activity item;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final format = item.group.currency.format;
    final actor = book.nameOf(item.actor);
    final title = switch (item.kind) {
      ActivityKind.expense => '$actor added ${item.subject}',
      ActivityKind.payment =>
        '$actor paid ${book.inlineNameOf(item.other ?? '')} ${format(item.cents)}',
      ActivityKind.comment => '$actor: ${item.subject}',
    };
    final icon = switch (item.kind) {
      ActivityKind.expense => Icons.receipt_long_rounded,
      ActivityKind.payment => Icons.handshake_rounded,
      ActivityKind.comment => Icons.chat_bubble_rounded,
    };
    return InkWell(
      onTap: () => context.push<void>(
        item.kind == ActivityKind.payment
            ? PaymentPage(paymentId: item.targetId)
            : ExpensePage(expenseId: item.targetId),
      ),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                PersonAvatar(item.actor, book: book, size: 44),
                Positioned(
                  right: -5,
                  bottom: -3,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 13, color: Color(item.group.color)),
                  ),
                ),
              ],
            ),
            const SizedBox(width: Gap.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  if (item.impact != 0)
                    Text(
                      item.impact > 0
                          ? 'You get back ${format(item.impact)}'
                          : 'You owe ${format(-item.impact)}',
                      style: context.text.bodySmall?.copyWith(
                        color: balanceColor(context, item.impact),
                      ),
                    )
                  else
                    Muted(item.group.name),
                ],
              ),
            ),
            if (isNew)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: CircleAvatar(
                  radius: 4,
                  backgroundColor: context.colors.tertiary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

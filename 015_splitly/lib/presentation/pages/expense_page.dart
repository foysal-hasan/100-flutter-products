import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import '../../domain/people.dart';
import '../../domain/split.dart';
import '../../domain/tab_book.dart';
import '../book_context.dart';
import '../widgets/comments_section.dart';
import '../widgets/common.dart';
import 'expense_form_page.dart';
import 'group_page.dart';
import 'repeating_page.dart';

/// Who paid, who owes what, the receipt and the conversation.
class ExpensePage extends StatelessWidget {
  const ExpensePage({super.key, required this.expenseId});

  final String expenseId;

  Future<void> _delete(BuildContext context, Expense expense) async {
    final cubit = context.read<CollectionCubit<Expense>>();
    if (!await cubit.remove(expense.id) || !context.mounted) return;
    context
      ..undoable('${expense.title} deleted', () => cubit.add(expense))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final expense = book.expense(expenseId);
    final group = expense == null ? null : book.group(expense.groupId);
    if (expense == null || group == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'This expense was deleted',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit expense',
            onPressed: () => context.push<void>(
              ExpenseFormPage(groupId: group.id, expense: expense),
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete expense',
            onPressed: () => _delete(context, expense),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      bottomNavigationBar: CommentInput(expenseId: expense.id),
      body: _ExpenseBody(expense: expense, group: group, book: book),
    );
  }
}

class _ExpenseBody extends StatelessWidget {
  const _ExpenseBody({
    required this.expense,
    required this.group,
    required this.book,
  });

  final Expense expense;
  final Group group;
  final TabBook book;

  @override
  Widget build(BuildContext context) {
    final format = group.currency.format;
    final impact = expense.impactOn(me);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        Center(child: CategoryBadge(expense.category, size: 72)),
        const SizedBox(height: Gap.md),
        Text(
          expense.title,
          textAlign: TextAlign.center,
          style: context.text.titleLarge,
        ),
        Text(
          format(expense.total),
          textAlign: TextAlign.center,
          style: context.text.displaySmall,
        ),
        Muted(
          '${Fmt.pattern('EEEE, d MMMM y', expense.date)} · added by '
          '${book.inlineNameOf(expense.createdBy)}',
          align: TextAlign.center,
        ),
        const SizedBox(height: Gap.md),
        Center(
          child: Pill(
            !expense.involves(me)
                ? 'You are not part of this'
                : impact == 0
                ? 'You are even here'
                : impact > 0
                ? 'You get back ${format(impact)}'
                : 'You owe ${format(-impact)}',
            color: balanceColor(context, impact),
          ),
        ),
        const SizedBox(height: Gap.lg),
        AppCard(
          onTap: () => context.push<void>(GroupPage(groupId: group.id)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Icon(group.kind.icon, color: Color(group.color)),
              const SizedBox(width: Gap.md),
              Expanded(child: Text(group.name, style: context.text.titleSmall)),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
        if (expense.repeatId != null) ...[
          const SizedBox(height: Gap.sm),
          AppCard(
            onTap: () => context.push<void>(RepeatingPage(groupId: group.id)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                const Icon(Icons.event_repeat_outlined),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Text(
                    'Part of a repeating expense',
                    style: context.text.titleSmall,
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ],
        if (expense.note.isNotEmpty) ...[
          const SizedBox(height: Gap.sm),
          AppCard(child: Text(expense.note, style: context.text.bodyMedium)),
        ],
        const SectionHeader('Paid by'),
        for (final MapEntry(:key, :value) in expense.paidBy.entries)
          _PersonAmount(id: key, amount: format(value), book: book),
        SectionHeader(switch (expense.split.mode) {
          SplitMode.equal => 'Split equally',
          SplitMode.exact => 'Split by amount',
          SplitMode.percent => 'Split by percent',
          SplitMode.weights => 'Split by parts',
          SplitMode.items => 'Split by items',
        }),
        for (final MapEntry(:key, :value) in expense.shares.entries)
          _PersonAmount(
            id: key,
            amount: format(value),
            book: book,
            detail: switch (expense.split.mode) {
              SplitMode.percent => '${expense.split.values[key]}%',
              SplitMode.weights => switch (expense.split.values[key]) {
                1 => '1 part',
                final parts => '$parts parts',
              },
              _ => null,
            },
          ),
        if (expense.split.items.isNotEmpty) ...[
          const SectionHeader('Receipt'),
          for (final item in expense.split.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name, style: context.text.bodyLarge),
                        Muted(item.sharedBy.map(book.nameOf).join(', ')),
                      ],
                    ),
                  ),
                  Text(format(item.cents), style: context.text.titleSmall),
                ],
              ),
            ),
        ],
        CommentsSection(expenseId: expense.id, book: book),
      ],
    );
  }
}

class _PersonAmount extends StatelessWidget {
  const _PersonAmount({
    required this.id,
    required this.amount,
    required this.book,
    this.detail,
  });

  final String id;
  final String amount;
  final TabBook book;
  final String? detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        PersonAvatar(id, book: book, size: 34),
        const SizedBox(width: Gap.md),
        Expanded(child: Text(book.nameOf(id), style: context.text.bodyLarge)),
        if (detail != null) ...[Muted(detail!), const SizedBox(width: Gap.md)],
        Text(amount, style: context.text.titleSmall),
      ],
    ),
  );
}

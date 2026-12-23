import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import '../../domain/tab_book.dart';
import '../book_context.dart';
import '../widgets/common.dart';
import 'expense_form_page.dart';

/// Rules that add expenses on their own.
class RepeatingPage extends StatelessWidget {
  const RepeatingPage({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final group = book.group(groupId);
    final items = book.repeating
        .where((r) => r.template.groupId == groupId)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Repeating expenses')),
      body: items.isEmpty || group == null
          ? EmptyState(
              icon: Icons.event_repeat_outlined,
              title: 'Nothing repeats yet',
              message:
                  'Choose "Repeats" when you add rent, internet or the pitch.',
              actionLabel: group == null ? null : 'Add expense',
              onAction: () =>
                  context.push<void>(ExpenseFormPage(groupId: groupId)),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                for (final r in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.md),
                    child: _RepeatingCard(r, group: group, book: book),
                  ),
                const Muted(
                  'Due expenses are added when you open the app. Everyone is '
                  'split as in the first one.',
                  maxLines: 2,
                  align: TextAlign.center,
                ),
              ],
            ),
    );
  }
}

class _RepeatingCard extends StatelessWidget {
  const _RepeatingCard(this.item, {required this.group, required this.book});

  final RepeatingExpense item;
  final Group group;
  final TabBook book;

  Future<void> _delete(BuildContext context) async {
    final cubit = context.read<CollectionCubit<RepeatingExpense>>();
    if (!await cubit.remove(item.id) || !context.mounted) return;
    context.undoable(
      '${item.template.title} no longer repeats',
      () => cubit.add(item),
    );
  }

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
    child: Column(
      children: [
        Row(
          children: [
            CategoryBadge(item.template.category),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.template.title, style: context.text.titleSmall),
                  Muted(
                    item.isPaused
                        ? '${item.frequency.label} · paused'
                        : '${item.frequency.label} · next '
                              '${Fmt.weekday(item.nextDate)}',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                group.currency.format(item.template.total),
                style: context.text.titleSmall,
              ),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => context
                  .read<CollectionCubit<RepeatingExpense>>()
                  .update(item.paused(!item.isPaused, DateTime.now())),
              child: Text(item.isPaused ? 'Resume' : 'Pause'),
            ),
            TextButton(
              onPressed: () => _delete(context),
              child: const Text('Stop'),
            ),
          ],
        ),
      ],
    ),
  );
}

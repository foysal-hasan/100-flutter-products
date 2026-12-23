import 'package:splitly/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/people.dart';
import '../../domain/reminder.dart';
import '../../domain/tab_book.dart';
import '../book_context.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/balances_section.dart';
import '../widgets/common.dart';
import '../widgets/expense_tile.dart';
import '../widgets/friend_sheet.dart';
import 'group_page.dart';

/// Balance with one person over all groups, with reminders and history.
class FriendPage extends StatelessWidget {
  const FriendPage({super.key, required this.personId});

  final String personId;

  Future<void> _remind(BuildContext context, TabBook book) async {
    final debts = book.debtsWith(personId).where((d) => d.$2.to == me);
    final text = reminderText(
      name: book.nameOf(personId),
      owed: book.balanceWith(personId),
      groups: [for (final (g, _) in debts) g.name],
      tone: context.readPreferences().tone,
    );
    final reminders = context.read<RemindersCubit>();
    final send = await context.sheet<bool>(
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Reminder', style: context.text.titleLarge),
          const SizedBox(height: Gap.lg),
          AppCard(child: Text(text, style: context.text.bodyLarge)),
          const SizedBox(height: Gap.sm),
          const Muted('Copy it and send it in your favourite messenger.'),
          const SizedBox(height: Gap.xl),
          FilledButton.icon(
            onPressed: () => context.pop(true),
            icon: const Icon(Icons.copy_rounded),
            label: const Text('Copy message'),
          ),
        ],
      ),
    );
    if (send != true) return;
    await Clipboard.setData(ClipboardData(text: text));
    reminders.markSent(personId);
    if (context.mounted) context.toast('Message copied');
  }

  Future<void> _delete(BuildContext context, Person person) async {
    final cubit = context.read<CollectionCubit<Person>>();
    if (!await cubit.remove(person.id) || !context.mounted) return;
    context
      ..undoable('${person.name} removed', () => cubit.add(person))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final person = book.person(personId);
    if (person == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'This person was removed',
        ),
      );
    }
    final balances = book.balanceWith(personId);
    final debts = book.debtsWith(personId);
    final last = context.watch<RemindersCubit>().state[personId];
    final owesMe = balances.values.any((v) => v > 0);
    final groups = book.groups.where((g) => g.members.contains(personId));
    final shared = book.expenses
        .where((e) => e.involves(me) && e.involves(personId))
        .take(8);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit person',
            onPressed: () =>
                context.sheet<String>((_) => FriendSheet(person: person)),
            icon: const Icon(Icons.edit_outlined),
          ),
          if (!book.isInAnyGroup(personId))
            IconButton(
              tooltip: 'Remove person',
              onPressed: () => _delete(context, person),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Center(child: PersonAvatar(personId, book: book, size: 84)),
          const SizedBox(height: Gap.md),
          Text(
            person.name,
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          if (person.contact.isNotEmpty)
            Muted(person.contact, align: TextAlign.center),
          const SizedBox(height: Gap.lg),
          if (balances.isEmpty)
            const Center(
              child: Pill('You two are settled', icon: Icons.check_rounded),
            ),
          for (final MapEntry(:key, :value) in balances.entries)
            Text(
              '${value > 0 ? 'Owes you' : 'You owe'} '
              '${key.format(value.abs())}',
              textAlign: TextAlign.center,
              style: context.text.titleLarge?.copyWith(
                color: balanceColor(context, value),
              ),
            ),
          if (owesMe) ...[
            const SizedBox(height: Gap.lg),
            OutlinedButton.icon(
              onPressed: canRemind(last, DateTime.now())
                  ? () => _remind(context, book)
                  : null,
              icon: const Icon(Icons.waving_hand_outlined, size: 20),
              label: Text(
                canRemind(last, DateTime.now())
                    ? 'Remind ${person.firstName}'
                    : 'Reminded ${Fmt.ago(last!)}',
              ),
            ),
          ],
          if (debts.isNotEmpty) ...[
            const SectionHeader('Open payments'),
            for (final (group, debt) in debts)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.sm),
                child: DebtCard(
                  debt,
                  group: group,
                  book: book,
                  showGroup: true,
                ),
              ),
          ],
          if (groups.isNotEmpty) ...[
            const SectionHeader('Shared groups'),
            Wrap(
              spacing: Gap.sm,
              runSpacing: 2,
              children: [
                for (final g in groups)
                  ActionChip(
                    avatar: Icon(g.kind.icon, size: 18, color: Color(g.color)),
                    label: Text(g.name),
                    onPressed: () =>
                        context.push<void>(GroupPage(groupId: g.id)),
                  ),
              ],
            ),
          ],
          if (shared.isNotEmpty) ...[
            const SectionHeader('Recent together'),
            for (final e in shared)
              ExpenseTile(
                e,
                book: book,
                detail:
                    '${book.group(e.groupId)?.name} · '
                    '${Fmt.dayMonth(e.date)}',
              ),
          ],
        ],
      ),
    );
  }
}

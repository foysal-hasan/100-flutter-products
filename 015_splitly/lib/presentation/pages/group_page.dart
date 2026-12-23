import 'package:splitly/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/export.dart';
import '../../domain/group.dart';
import '../../domain/tab_book.dart';
import '../book_context.dart';
import '../widgets/balances_section.dart';
import '../widgets/common.dart';
import '../widgets/expense_tile.dart';
import '../widgets/group_banner.dart';
import '../widgets/stats_section.dart';
import 'expense_form_page.dart';
import 'group_form_page.dart';
import 'repeating_page.dart';
import 'settle_page.dart';

enum _Section {
  expenses('Expenses'),
  balances('Balances'),
  stats('Stats');

  const _Section(this.label);

  final String label;
}

class GroupPage extends StatefulWidget {
  const GroupPage({super.key, required this.groupId});

  final String groupId;

  @override
  State<GroupPage> createState() => _GroupPageState();
}

class _GroupPageState extends State<GroupPage> {
  _Section _section = _Section.expenses;

  Future<void> _export(TabBook book, Group group) async {
    await Clipboard.setData(ClipboardData(text: groupToCsv(book, group)));
    if (mounted) context.toast('${group.name} copied as CSV');
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final group = book.group(widget.groupId);
    if (group == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.groups_outlined,
          title: 'This group was deleted',
        ),
      );
    }
    final expenses = book.expensesOf(group.id);
    final debts = book.debtsIn(group);
    return Scaffold(
      appBar: AppBar(
        title: Text(group.name),
        actions: [
          IconButton(
            tooltip: 'Edit group',
            onPressed: () => context.push<void>(GroupFormPage(group: group)),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'More',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () =>
                    context.push<void>(RepeatingPage(groupId: group.id)),
                child: const Text('Repeating expenses'),
              ),
              PopupMenuItem(
                value: () => _export(book, group),
                child: const Text('Copy as CSV'),
              ),
            ],
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Row(
            spacing: Gap.md,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: debts.isEmpty
                      ? null
                      : () => context.push<void>(SettlePage(groupId: group.id)),
                  child: const Text('Settle up'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: group.isArchived
                      ? null
                      : () => context.push<void>(
                          ExpenseFormPage(groupId: group.id),
                        ),
                  child: const Text('Add expense'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          _Header(group: group, book: book),
          const SizedBox(height: Gap.lg),
          SegmentedButton<_Section>(
            showSelectedIcon: false,
            segments: [
              for (final s in _Section.values)
                ButtonSegment(value: s, label: Text(s.label)),
            ],
            selected: {_section},
            onSelectionChanged: (v) => setState(() => _section = v.first),
          ),
          const SizedBox(height: Gap.sm),
          switch (_section) {
            _Section.expenses => _Timeline(book: book, group: group),
            _Section.balances => BalancesSection(book: book, group: group),
            _Section.stats => StatsSection(
              expenses: expenses,
              group: group,
              book: book,
            ),
          },
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.group, required this.book});

  final Group group;
  final TabBook book;

  @override
  Widget build(BuildContext context) {
    final net = book.myBalanceIn(group);
    final white = context.text.bodyMedium?.copyWith(color: Colors.white);
    return GroupBanner(
      group: group,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    net == 0
                        ? 'You are settled up'
                        : net > 0
                        ? 'You are owed'
                        : 'You owe',
                    style: white,
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      group.currency.format(net.abs()),
                      style: context.text.headlineMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AvatarStack(
              group.members,
              book: book,
              size: 36,
              max: 4,
              border: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

/// Expenses and payments in one list, grouped by month.
class _Timeline extends StatelessWidget {
  const _Timeline({required this.book, required this.group});

  final TabBook book;
  final Group group;

  @override
  Widget build(BuildContext context) {
    final entries = <(DateTime, Widget)>[
      for (final e in book.expensesOf(group.id))
        (e.date, ExpenseTile(e, book: book)),
      for (final p in book.paymentsOf(group.id))
        (p.date, PaymentTile(p, book: book)),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    if (entries.isEmpty) {
      return const EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No expenses yet',
        message: 'Add the first one and Splitly keeps the score.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, (date, tile)) in entries.indexed) ...[
          if (i == 0 ||
              entries[i - 1].$1.month != date.month ||
              entries[i - 1].$1.year != date.year)
            SectionHeader(
              Fmt.pattern('MMMM y', date),
              padding: const EdgeInsets.only(top: 14, bottom: 2),
            ),
          tile,
        ],
      ],
    );
  }
}

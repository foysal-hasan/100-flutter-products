import 'package:timesheet_pro/core/core.dart';

import '../../domain/expense.dart';
import '../../domain/project.dart';
import '../widgets/entry_tile.dart';
import '../work_context.dart';
import 'expense_form_page.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  bool _unbilledOnly = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Expenses')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'add_expense',
      onPressed: () => context.push<void>(const ExpenseFormPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Expense'),
    ),
    body: CollectionView<Expense>(
      empty: const EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No expenses yet',
        message: 'Costs you pass on to clients appear on their next invoice.',
      ),
      builder: (context, all) {
        final shown =
            all
                .where((e) => !_unbilledOnly || (e.billable && !e.isInvoiced))
                .toList()
              ..sort((a, b) => b.date.compareTo(a.date));
        final months = {
          for (final e in shown) DateTime(e.date.year, e.date.month),
        };
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          children: [
            ChoiceChips<bool>(
              values: const [false, true],
              selected: _unbilledOnly,
              labelOf: (u) => u ? 'To be invoiced' : 'All',
              onSelected: (u) => setState(() => _unbilledOnly = u),
            ),
            if (shown.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 16),
                child: AppCard(child: Text('Every expense is invoiced.')),
              ),
            for (final month in months) ...[
              Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        Fmt.pattern('MMMM y', month),
                        style: context.text.titleMedium,
                      ),
                    ),
                    Text(
                      context.money(
                        shown
                            .where((e) => _inMonth(e, month))
                            .fold(0, (sum, e) => sum + e.cents),
                      ),
                      style: context.text.titleSmall,
                    ),
                  ],
                ),
              ),
              ListCard(
                children: [
                  for (final e in shown.where((e) => _inMonth(e, month)))
                    _ExpenseTile(expense: e),
                ],
              ),
            ],
          ],
        );
      },
    ),
  );

  static bool _inMonth(Expense e, DateTime month) =>
      e.date.year == month.year && e.date.month == month.month;
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final project = context.find<Project>(expense.projectId);
    return ListTile(
      leading: Icon(
        Icons.circle,
        size: 14,
        color: Color(project?.color ?? 0xFF64748B),
      ),
      title: Text(expense.description),
      subtitle: Text(
        '${Fmt.dayMonth(expense.date)} · ${project?.name ?? 'Removed project'}',
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(context.money(expense.cents), style: context.text.titleSmall),
          Text(
            expense.isInvoiced
                ? 'Invoiced'
                : expense.billable
                ? 'Unbilled'
                : 'Own cost',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      onTap: () => context.push<void>(ExpenseFormPage(expense: expense)),
    );
  }
}

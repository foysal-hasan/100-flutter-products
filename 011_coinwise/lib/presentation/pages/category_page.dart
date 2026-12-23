import 'package:coinwise/core/core.dart';

import '../../domain/budget.dart';
import '../../domain/category.dart';
import '../books_context.dart';
import '../widgets/budget_bar.dart';
import '../widgets/entry_tile.dart';
import '../widgets/period_switcher.dart';
import 'budget_form_page.dart';
import 'category_form_page.dart';

/// Six-month history, budget and entries of one category.
class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context) {
    final books = context.watchBooks();
    final prefs = context.watchPreferences();
    final now = DateTime.now();
    final current = prefs.periodOf(now);
    final selected = context.watchPeriod();
    final Category category = books.category(categoryId);
    final ledger = books.ledger.where((e) => e.categoryId == categoryId);
    final periods = current.trailing(6);
    final totals = [
      for (final p in periods)
        ledger.within(p).total(income: category.isIncome),
    ];
    final average = totals.fold<double>(0, (s, v) => s + v) / totals.length;
    final entries = ledger.within(selected).latest;
    final budget = books.budgets
        .where((b) => b.categoryId == categoryId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(category.name),
        actions: [
          IconButton(
            tooltip: 'Edit category',
            onPressed: () =>
                context.push<void>(CategoryFormPage(category: category)),
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(
            'Six-month average',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          Text(prefs.money(average), style: context.text.headlineMedium),
          const SizedBox(height: Gap.lg),
          BarChart(
            height: 170,
            color: Color(category.color),
            highlight: periods.contains(selected)
                ? periods.indexOf(selected)
                : null,
            format: (v) => prefs.money(v, whole: true),
            points: [
              for (final (i, p) in periods.indexed)
                ChartPoint(p.shortLabel, totals[i]),
            ],
          ),
          if (!category.isIncome) ...[
            const SizedBox(height: Gap.xl),
            if (budget == null)
              OutlinedButton.icon(
                onPressed: () =>
                    context.push<void>(BudgetFormPage(categoryId: categoryId)),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Set a monthly budget'),
              )
            else
              BudgetCard(
                status: BudgetStatus.of(budget, books.ledger, selected, now),
                category: category,
                pace: selected.elapsedDays(now) / selected.days,
                onTap: () => context.push<void>(BudgetFormPage(budget: budget)),
              ),
          ],
          SectionHeader(
            selected.label,
            padding: const EdgeInsets.only(top: Gap.xl, bottom: Gap.xs),
          ),
          if (entries.isEmpty)
            Text(
              'No entries in this period.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          for (final e in entries)
            EntryTile(
              e,
              books: books,
              detail:
                  '${Fmt.weekday(e.date)} · ${books.walletName(e.walletId)}',
            ),
        ],
      ),
    );
  }
}

import 'package:coinwise/core/core.dart';

import '../../domain/books.dart';
import '../../domain/entry.dart';
import '../../domain/money.dart';
import '../../domain/recurring.dart';
import '../books_context.dart';
import '../widgets/bill_tile.dart';
import '../widgets/budget_bar.dart';
import '../widgets/period_switcher.dart';
import 'budget_form_page.dart';
import 'category_page.dart';
import 'recurring_form_page.dart';

/// Budgets and recurring money, the two halves of planning a month.
class PlanPage extends StatefulWidget {
  const PlanPage({super.key});

  @override
  State<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> {
  bool _recurring = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Plan'),
      actions: [
        IconButton(
          tooltip: _recurring ? 'New recurring entry' : 'New budget',
          onPressed: () => context.push<void>(
            _recurring ? const RecurringFormPage() : const BudgetFormPage(),
          ),
          icon: const Icon(Icons.add_rounded),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<Entry>(
      builder: (context, _) {
        final books = context.watchBooks();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('Budgets')),
                ButtonSegment(value: true, label: Text('Recurring')),
              ],
              selected: {_recurring},
              onSelectionChanged: (v) => setState(() => _recurring = v.first),
            ),
            const SizedBox(height: Gap.sm),
            if (_recurring) _Recurring(books) else _Budgets(books),
          ],
        );
      },
    ),
  );
}

class _Budgets extends StatelessWidget {
  const _Budgets(this.books);

  final Books books;

  @override
  Widget build(BuildContext context) {
    final prefs = context.watchPreferences();
    final now = DateTime.now();
    final period = context.watchPeriod();
    final statuses = books.budgetStatuses(period, now);
    if (statuses.isEmpty) {
      return EmptyState(
        icon: Icons.track_changes_rounded,
        title: 'Give your money a limit',
        message:
            'Set a budget for a category and get a warning before it runs out.',
        actionLabel: 'Create a budget',
        onAction: () => context.push<void>(const BudgetFormPage()),
      );
    }
    final available = sumCents(statuses.map((s) => s.available));
    final spent = sumCents(statuses.map((s) => s.spent));
    final left = cents(available - spent);
    final pace = period.elapsedDays(now) / period.days;
    final days = period.remainingDays(now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PeriodSwitcher(),
        const SizedBox(height: Gap.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    left < 0 ? 'Over budget by' : 'Left to spend',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    prefs.money(left.abs()),
                    style: context.text.displaySmall?.copyWith(
                      color: left < 0 ? context.colors.error : null,
                    ),
                  ),
                ],
              ),
            ),
            if (days > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Pill('$days ${days == 1 ? 'day' : 'days'} left'),
              ),
          ],
        ),
        const SizedBox(height: Gap.sm),
        BudgetBar(
          ratio: available <= 0 ? 1 : spent / available,
          color: left < 0 ? context.colors.error : context.colors.primary,
          pace: pace,
          height: 14,
        ),
        const SizedBox(height: 6),
        Text(
          '${prefs.money(spent)} spent of ${prefs.money(available)}. '
          '${pace < 1 ? 'The marker shows today.' : ''}',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.lg),
        for (final s in statuses)
          Padding(
            padding: const EdgeInsets.only(bottom: Gap.md),
            child: BudgetCard(
              status: s,
              category: books.category(s.budget.categoryId),
              pace: pace,
              onTap: () => context.push<void>(
                CategoryPage(categoryId: s.budget.categoryId),
              ),
            ),
          ),
        if (books.unbudgeted.isNotEmpty) ...[
          const SectionHeader('Without a budget'),
          Wrap(
            spacing: Gap.sm,
            children: [
              for (final c in books.unbudgeted)
                ActionChip(
                  avatar: const Icon(Icons.add_rounded, size: 18),
                  label: Text(c.name),
                  onPressed: () =>
                      context.push<void>(BudgetFormPage(categoryId: c.id)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Recurring extends StatelessWidget {
  const _Recurring(this.books);

  final Books books;

  @override
  Widget build(BuildContext context) {
    final prefs = context.watchPreferences();
    final now = DateTime.now();
    if (books.rules.isEmpty) {
      return EmptyState(
        icon: Icons.event_repeat_rounded,
        title: 'No recurring entries',
        message: 'Add rent, subscriptions and pay days once and stop retyping.',
        actionLabel: 'Add recurring entry',
        onAction: () => context.push<void>(const RecurringFormPage()),
      );
    }
    double monthly({required bool income}) => sumCents(
      books.schedule
          .where((r) => r.isIncome == income)
          .map((r) => r.monthlyAmount),
    );
    final due = [
      for (final r in books.schedule)
        if (r.daysUntilDue(now) <= 0) r,
    ];
    final later = [
      for (final r in books.schedule)
        if (r.daysUntilDue(now) > 0) r,
    ];
    final paused = books.rules.where((r) => r.isPaused).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: Gap.md),
        Row(
          spacing: Gap.sm,
          children: [
            Expanded(
              child: StatTile(
                icon: Icons.south_west_rounded,
                label: 'Monthly income',
                value: prefs.money(monthly(income: true)),
              ),
            ),
            Expanded(
              child: StatTile(
                icon: Icons.north_east_rounded,
                color: context.colors.tertiary,
                label: 'Monthly bills',
                value: prefs.money(monthly(income: false)),
              ),
            ),
          ],
        ),
        for (final (title, rules) in [
          ('Due now', due),
          ('Coming up', later),
          ('Paused', paused),
        ])
          if (rules.isNotEmpty) ...[
            SectionHeader(title),
            for (final RecurringRule r in rules)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.sm),
                child: BillTile(
                  r,
                  books: books,
                  onTap: () => context.push<void>(RecurringFormPage(rule: r)),
                ),
              ),
          ],
      ],
    );
  }
}

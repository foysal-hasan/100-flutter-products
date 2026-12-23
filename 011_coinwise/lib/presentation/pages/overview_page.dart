import 'package:coinwise/core/core.dart';

import '../../domain/books.dart';
import '../../domain/entry.dart';
import '../../domain/ledger.dart';
import '../../domain/period.dart';
import '../books_context.dart';
import '../cubits/period_cubit.dart';
import '../widgets/entry_tile.dart';
import '../widgets/overview_cards.dart';
import '../widgets/period_switcher.dart';
import '../widgets/planning_cards.dart';
import 'alerts_page.dart';
import 'category_page.dart';
import 'coinwise_settings_page.dart';
import 'due_page.dart';
import 'entry_form_page.dart';

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Coinwise'),
      actions: [
        const AlertsButton(),
        IconButton(
          tooltip: 'Settings',
          onPressed: () => context.push<void>(const CoinwiseSettingsPage()),
          icon: const Icon(Icons.settings_outlined),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'add-overview',
      backgroundColor: context.colors.primary,
      foregroundColor: context.colors.onPrimary,
      onPressed: () => context.push<void>(const EntryFormPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add entry'),
    ),
    body: CollectionView<Entry>(
      builder: (context, _) => _OverviewBody(
        books: context.watchBooks(),
        period: context.watchPeriod(),
        isCurrent: context.watch<PeriodCubit>().state == 0,
      ),
    ),
  );
}

class _OverviewBody extends StatelessWidget {
  const _OverviewBody({
    required this.books,
    required this.period,
    required this.isCurrent,
  });

  final Books books;
  final Period period;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final Ledger ledger = books.ledger.within(period);
    final categories = ledger.byCategory();
    final due = books.waiting(now);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
      children: [
        const PeriodSwitcher(),
        const SizedBox(height: Gap.md),
        SpendRing(ledger: ledger, books: books),
        const SizedBox(height: Gap.xl),
        FlowCard(ledger),
        if (isCurrent) ...[
          const SizedBox(height: Gap.md),
          SafeToSpendCard(books: books, period: period),
          if (due.isNotEmpty) ...[
            const SizedBox(height: Gap.md),
            WaitingCard(
              rules: due,
              onTap: () => context.push<void>(const DuePage()),
            ),
          ],
        ],
        if (categories.isNotEmpty) ...[
          const SectionHeader('Where it went'),
          for (final c in categories)
            CategoryShareRow(
              category: books.category(c.key),
              amount: c.value,
              share: c.value / ledger.expense,
              onTap: () => context.push<void>(CategoryPage(categoryId: c.key)),
            ),
        ],
        SectionHeader(
          'Latest',
          actionLabel: 'See all',
          onAction: () => AppShell.goTo(context, 1),
        ),
        if (ledger.entries.isEmpty)
          Text(
            'Nothing recorded in this period yet.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        for (final e in ledger.latest.take(5)) EntryTile(e, books: books),
      ],
    );
  }
}

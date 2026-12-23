import 'package:coinwise/core/core.dart';

import '../../domain/books.dart';
import '../../domain/budget.dart';
import '../../domain/entry.dart';
import '../books_context.dart';
import '../widgets/budget_bar.dart';
import '../widgets/category_icon.dart';
import '../widgets/entry_tile.dart';
import 'category_page.dart';
import 'entry_form_page.dart';
import 'merchant_page.dart';
import 'recurring_form_page.dart';
import 'wallet_page.dart';

/// Everything about one entry, with links to its category, account and merchant.
class EntryPage extends StatelessWidget {
  const EntryPage({super.key, required this.entryId});

  final String entryId;

  Future<void> _delete(BuildContext context, Entry entry) async {
    final cubit = context.read<CollectionCubit<Entry>>();
    if (!await cubit.remove(entry.id) || !context.mounted) return;
    context
      ..undoable('${entry.title} deleted', () => cubit.add(entry))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final books = context.watchBooks();
    final entry = books.entries.where((e) => e.id == entryId).firstOrNull;
    if (entry == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'This entry was deleted',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit entry',
            onPressed: () => context.push<void>(EntryFormPage(entry: entry)),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'More',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () => context.push<void>(EntryFormPage(copyOf: entry)),
                child: const Text('Duplicate'),
              ),
              PopupMenuItem(
                value: () =>
                    context.push<void>(RecurringFormPage(fromEntry: entry)),
                child: const Text('Make recurring'),
              ),
              PopupMenuItem(
                value: () => _delete(context, entry),
                child: const Text('Delete'),
              ),
            ],
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: _EntryBody(entry: entry, books: books),
    );
  }
}

class _EntryBody extends StatelessWidget {
  const _EntryBody({required this.entry, required this.books});

  final Entry entry;
  final Books books;

  @override
  Widget build(BuildContext context) {
    final category = books.category(entry.categoryId);
    final wallet = books.wallet(entry.walletId);
    final rule = books.rules.where((r) => r.id == entry.ruleId).firstOrNull;
    final now = DateTime.now();
    final period = context.watchPreferences().periodOf(entry.date);
    final budget = books.budgets
        .where((b) => b.categoryId == entry.categoryId)
        .firstOrNull;
    final others = books.ledger
        .where((e) => e.title == entry.title && e.id != entry.id)
        .latest;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        Center(child: CategoryIcon(category, size: 68)),
        const SizedBox(height: Gap.md),
        Text(
          context.watchPreferences().signed(entry.signedAmount),
          textAlign: TextAlign.center,
          style: context.text.displaySmall?.copyWith(
            color: entry.isIncome ? context.colors.primary : null,
          ),
        ),
        Text(
          entry.title,
          textAlign: TextAlign.center,
          style: context.text.titleMedium,
        ),
        Text(
          Fmt.pattern('EEEE, d MMMM y', entry.date),
          textAlign: TextAlign.center,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.xl),
        Card(
          child: Column(
            children: [
              _LinkRow(
                label: 'Category',
                value: category.name,
                onTap: category.id.isEmpty
                    ? null
                    : () => context.push<void>(
                        CategoryPage(categoryId: category.id),
                      ),
              ),
              const Divider(indent: 16),
              _LinkRow(
                label: 'Account',
                value: books.walletName(entry.walletId),
                onTap: wallet == null
                    ? null
                    : () => context.push<void>(WalletPage(walletId: wallet.id)),
              ),
              if (rule != null) ...[
                const Divider(indent: 16),
                _LinkRow(
                  label: 'Repeats',
                  value: rule.frequency.label,
                  onTap: () =>
                      context.push<void>(RecurringFormPage(rule: rule)),
                ),
              ],
              if (entry.receipt.isNotEmpty) ...[
                const Divider(indent: 16),
                _LinkRow(label: 'Receipt', value: entry.receipt),
              ],
            ],
          ),
        ),
        if (entry.note.isNotEmpty) ...[
          const SizedBox(height: Gap.md),
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.sticky_note_2_outlined,
                  size: 20,
                  color: context.colors.onSurfaceVariant,
                ),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Text(entry.note, style: context.text.bodyMedium),
                ),
              ],
            ),
          ),
        ],
        if (budget != null) ...[
          SectionHeader('${category.name} budget'),
          BudgetCard(
            status: BudgetStatus.of(budget, books.ledger, period, now),
            category: category,
            pace: period.elapsedDays(now) / period.days,
            onTap: () =>
                context.push<void>(CategoryPage(categoryId: category.id)),
          ),
        ],
        if (others.isNotEmpty) ...[
          SectionHeader(
            'More from ${entry.title}',
            actionLabel: 'All ${others.length + 1}',
            onAction: () =>
                context.push<void>(MerchantPage(merchant: entry.title)),
          ),
          for (final e in others.take(3))
            EntryTile(e, books: books, detail: Fmt.date(e.date)),
        ],
      ],
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Text(
            label,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: Gap.lg),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall,
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: context.colors.onSurfaceVariant,
            ),
        ],
      ),
    ),
  );
}

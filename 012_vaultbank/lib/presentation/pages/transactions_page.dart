import 'package:vaultbank/core/core.dart';

import '../../domain/money.dart';
import '../../domain/transaction.dart';
import '../../domain/transaction_filter.dart';
import '../bank_context.dart';
import '../widgets/transaction_filter_sheet.dart';
import '../widgets/transaction_tile.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final _search = TextEditingController();
  TransactionFilter _filter = const TransactionFilter();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() => _filter = const TransactionFilter());
  }

  Future<void> _openFilters() async {
    final bank = context.readBank();
    final next = await context.sheet<TransactionFilter>(
      (_) => TransactionFilterSheet(initial: _filter, bank: bank),
    );
    if (next != null && mounted) setState(() => _filter = next);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('History')),
    body: CollectionView<BankTransaction>(
      builder: (context, items) {
        final results = _filter.apply(items, DateTime.now());
        final categories = {for (final t in items) t.category}.toList()..sort();
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                spacing: Gap.sm,
                children: [
                  Expanded(
                    child: SearchField(
                      controller: _search,
                      hint: 'Name, message or reference',
                      onChanged: (value) =>
                          setState(() => _filter = _filter.withQuery(value)),
                    ),
                  ),
                  Badge.count(
                    count: _filter.activeCount,
                    isLabelVisible: _filter.activeCount > 0,
                    child: IconButton.outlined(
                      tooltip: 'Filter and sort',
                      onPressed: _openFilters,
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ),
                ],
              ),
            ),
            ChoiceChips<String?>(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              values: [null, ...categories],
              labelOf: (c) => c ?? 'All',
              selected: _filter.category,
              onSelected: (value) =>
                  setState(() => _filter = _filter.withCategory(value)),
            ),
            Expanded(
              child: results.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No matches',
                      message: 'No transaction fits these filters.',
                      actionLabel: 'Clear filters',
                      onAction: _clear,
                    )
                  : _ResultList(
                      results: results,
                      byDay: _filter.sort != TransactionSort.largest,
                    ),
            ),
          ],
        );
      },
    ),
  );
}

class _ResultList extends StatelessWidget {
  const _ResultList({required this.results, required this.byDay});

  final List<BankTransaction> results;
  final bool byDay;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.labelMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final total = sumCents(results.map((t) => t.amount));
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: results.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Text(
            '${results.length} '
            '${results.length == 1 ? 'transaction' : 'transactions'} · '
            '${signedMoney(total)}',
            style: muted,
          );
        }
        final t = results[index - 1];
        final startsDay =
            byDay && (index == 1 || !results[index - 2].date.isSameDay(t.date));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (startsDay)
              Padding(
                padding: const EdgeInsets.only(top: Gap.lg, bottom: 2),
                child: Text(
                  t.date.isSameDay(DateTime.now())
                      ? 'Today'
                      : Fmt.weekday(t.date),
                  style: muted,
                ),
              ),
            TransactionTile(
              t,
              detail: byDay ? '${t.category} · ${Fmt.time(t.date)}' : null,
            ),
          ],
        );
      },
    );
  }
}

import 'package:wanderly/core/core.dart';

import '../../domain/expense.dart';
import '../../domain/trip.dart';
import '../travel_context.dart';
import '../widgets/expense_tile.dart';
import '../widgets/kinds.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key, required this.tripId});

  final String tripId;

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  final _search = TextEditingController();
  ActivityKind? _category;
  ExpenseSort _sort = ExpenseSort.newest;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watchTrip(widget.tripId);
    if (trip == null) return const Scaffold();
    final ledger = context.watchLedger(trip);
    final isFiltered = _category != null || _search.text.isNotEmpty;
    final shown = filterExpenses(
      isFiltered ? ledger.spending : ledger.expenses,
      query: _search.text,
      category: _category,
      sort: _sort,
    );
    final total = shown
        .where((e) => !e.isRepayment)
        .fold(0, (sum, e) => sum + e.tripCents);
    return Scaffold(
      appBar: AppBar(
        title: const Text('All expenses'),
        actions: [
          IconButton(
            tooltip: _sort == ExpenseSort.newest
                ? 'Sort by amount'
                : 'Sort by date',
            onPressed: () => setState(
              () => _sort = _sort == ExpenseSort.newest
                  ? ExpenseSort.largest
                  : ExpenseSort.newest,
            ),
            icon: Icon(
              _sort == ExpenseSort.newest
                  ? Icons.schedule_rounded
                  : Icons.bar_chart_rounded,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          SearchField(
            controller: _search,
            hint: 'Search ${trip.title}',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          ChoiceChips<ActivityKind?>(
            values: const [null, ...ActivityKind.values],
            selected: _category,
            labelOf: (k) => k?.label ?? 'All',
            onSelected: (k) => setState(() => _category = k),
          ),
          SectionHeader(
            '${cents(total, trip.currency)} '
            '${_sort == ExpenseSort.newest ? 'newest first' : 'largest first'}',
          ),
          if (shown.isEmpty)
            EmptyState(
              icon: Icons.receipt_long_outlined,
              title: isFiltered ? 'No matching expenses' : 'No expenses yet',
              actionLabel: isFiltered ? 'Clear filters' : null,
              onAction: () => setState(() {
                _search.clear();
                _category = null;
              }),
            ),
          for (final e in shown) ExpenseTile(expense: e, trip: trip),
        ],
      ),
    );
  }
}

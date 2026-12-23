import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import '../book_context.dart';
import '../widgets/common.dart';
import '../widgets/expense_tile.dart';

/// Finds expenses over all groups by text, group, category and person.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _search = TextEditingController();
  String _query = '';
  String? _groupId;
  ExpenseCategory? _category;
  bool _largestFirst = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() {
      _query = '';
      _groupId = null;
      _category = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final results = book.expenses.where((e) {
      final text =
          '${e.title} ${e.note} ${e.category.label} '
          '${e.paidBy.keys.map(book.fullNameOf).join(' ')} '
          '${e.split.items.map((i) => i.name).join(' ')}';
      return (_groupId == null || e.groupId == _groupId) &&
          (_category == null || e.category == _category) &&
          text.toLowerCase().contains(_query.trim().toLowerCase());
    }).toList();
    if (_largestFirst) results.sort((a, b) => b.total.compareTo(a.total));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        actions: [
          IconButton(
            tooltip: _largestFirst ? 'Newest first' : 'Largest first',
            onPressed: () => setState(() => _largestFirst = !_largestFirst),
            icon: Icon(
              _largestFirst ? Icons.schedule_rounded : Icons.sort_rounded,
            ),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: SearchField(
              controller: _search,
              hint: 'Expense, person, note or item',
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          ChoiceChips<String?>(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            values: [null, for (final g in book.groups) g.id],
            labelOf: (id) =>
                id == null ? 'All groups' : book.group(id)?.name ?? '',
            selected: _groupId,
            onSelected: (id) => setState(() => _groupId = id),
          ),
          const SizedBox(height: Gap.sm),
          ChoiceChips<ExpenseCategory?>(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            values: const [null, ...ExpenseCategory.values],
            labelOf: (c) => c?.label ?? 'Any category',
            selected: _category,
            onSelected: (c) => setState(() => _category = c),
          ),
          Expanded(
            child: results.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matches',
                    message: 'No expense fits this search.',
                    actionLabel: 'Clear filters',
                    onAction: _clear,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    itemCount: results.length + 1,
                    itemBuilder: (context, i) {
                      if (i == 0) {
                        return Muted(
                          '${results.length} '
                          '${results.length == 1 ? 'expense' : 'expenses'}',
                        );
                      }
                      final e = results[i - 1];
                      final group = book.group(e.groupId);
                      return ExpenseTile(
                        e,
                        book: book,
                        detail:
                            '${group?.currency.format(e.total)} · '
                            '${group?.name} · ${Fmt.dayMonth(e.date)}',
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

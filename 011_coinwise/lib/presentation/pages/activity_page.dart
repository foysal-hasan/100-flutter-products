import 'package:coinwise/core/core.dart';

import '../../domain/books.dart';
import '../../domain/entry.dart';
import '../../domain/entry_filter.dart';
import '../../domain/ledger.dart';
import '../books_context.dart';
import '../widgets/entry_tile.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/period_switcher.dart';
import 'calendar_page.dart';
import 'entry_form_page.dart';
import 'export_page.dart';

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  final _search = TextEditingController();
  EntryFilter _filter = const EntryFilter();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final books = context.readBooks();
    final next = await context.sheet<EntryFilter>(
      (_) => FilterSheet(initial: _filter, books: books),
    );
    if (next != null && mounted) setState(() => _filter = next);
  }

  void _clear() {
    _search.clear();
    setState(() => _filter = const EntryFilter());
  }

  @override
  Widget build(BuildContext context) {
    final period = context.watchPeriod();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        actions: [
          IconButton(
            tooltip: 'Spending calendar',
            onPressed: () => context.push<void>(const CalendarPage()),
            icon: const Icon(Icons.calendar_month_outlined),
          ),
          IconButton(
            tooltip: 'Export',
            onPressed: () => context.push<void>(const ExportPage()),
            icon: const Icon(Icons.ios_share_rounded),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add-activity',
        tooltip: 'Add entry',
        backgroundColor: context.colors.primary,
        foregroundColor: context.colors.onPrimary,
        onPressed: () => context.push<void>(const EntryFormPage()),
        child: const Icon(Icons.add_rounded),
      ),
      body: CollectionView<Entry>(
        builder: (context, items) {
          final books = context.watchBooks();
          final entries = _filter.apply(
            _filter.allTime ? items : books.ledger.within(period).entries,
            books,
          );
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Row(
                  spacing: Gap.sm,
                  children: [
                    Expanded(
                      child: SearchField(
                        controller: _search,
                        hint: 'Merchant, note or receipt',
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
              if (!_filter.allTime)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: PeriodSwitcher(),
                ),
              ChoiceChips<bool?>(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                values: const [null, false, true],
                labelOf: (v) => switch (v) {
                  null => 'All',
                  true => 'Income',
                  false => 'Expenses',
                },
                selected: _filter.income,
                onSelected: (value) =>
                    setState(() => _filter = _filter.withIncome(value)),
              ),
              Expanded(
                child: entries.isEmpty
                    ? _filter.isActive
                          ? EmptyState(
                              icon: Icons.search_off_rounded,
                              title: 'No matches',
                              message: 'No entry fits these filters.',
                              actionLabel: 'Clear filters',
                              onAction: _clear,
                            )
                          : EmptyState(
                              icon: Icons.receipt_long_outlined,
                              title: 'Nothing here yet',
                              message: 'Entries of this month appear here.',
                              actionLabel: 'Add entry',
                              onAction: () =>
                                  context.push<void>(const EntryFormPage()),
                            )
                    : _EntryList(
                        entries: entries,
                        books: books,
                        groupByDay: _filter.sort.isByDate,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EntryList extends StatelessWidget {
  const _EntryList({
    required this.entries,
    required this.books,
    required this.groupByDay,
  });

  final List<Entry> entries;
  final Books books;
  final bool groupByDay;

  @override
  Widget build(BuildContext context) {
    final prefs = context.watchPreferences();
    final ledger = Ledger(entries);
    final muted = context.text.labelMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 96),
      itemCount: entries.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Text(
            '${entries.length} ${entries.length == 1 ? 'entry' : 'entries'} · '
            '${prefs.signed(ledger.net)}',
            style: muted,
          );
        }
        final entry = entries[index - 1];
        final startsDay =
            index == 1 || !entries[index - 2].date.isSameDay(entry.date);
        if (!groupByDay || !startsDay) {
          return EntryTile(
            entry,
            books: books,
            detail: groupByDay ? null : Fmt.date(entry.date),
          );
        }
        final day = ledger.where((e) => e.date.isSameDay(entry.date));
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: Gap.lg, bottom: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.date.isSameDay(DateTime.now())
                          ? 'Today'
                          : Fmt.weekday(entry.date),
                      style: muted,
                    ),
                  ),
                  Text(prefs.signed(day.net), style: muted),
                ],
              ),
            ),
            EntryTile(entry, books: books),
          ],
        );
      },
    );
  }
}

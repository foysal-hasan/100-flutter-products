import 'package:flutter/services.dart';
import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../../domain/insights.dart';
import '../../domain/money.dart';
import '../pots.dart';
import '../widgets/entry_tile.dart';
import '../widgets/kit.dart';

/// Every movement across all pots, by month.
class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  final _search = TextEditingController();
  EntryFilter _filter = EntryFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _export(List<Entry> entries, Map<String, Goal> goals) async {
    String cell(String v) => '"${v.replaceAll('"', '""')}"';
    final csv = [
      'Date,Pot,Amount,Source,From,Note',
      for (final e in entries)
        [
          Fmt.pattern('yyyy-MM-dd', e.date),
          cell(goals[e.goalId]?.name ?? 'Removed'),
          e.amount.toStringAsFixed(2),
          e.source.label,
          cell(e.by),
          cell(e.note),
        ].join(','),
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: csv));
    if (mounted) context.toast('Copied ${entries.length} entries as CSV');
  }

  @override
  Widget build(BuildContext context) {
    final goals = {for (final g in context.watchAll<Goal>()) g.id: g};
    final needle = _search.text.trim().toLowerCase();
    final visible = context.watchAll<Entry>().where((e) {
      final text = '${goals[e.goalId]?.name} ${e.note} ${e.by}'.toLowerCase();
      return _filter.matches(e) && text.contains(needle);
    }).toList()..sort((a, b) => b.date.compareTo(a.date));
    final months = <DateTime, List<Entry>>{};
    for (final e in visible) {
      months.putIfAbsent(monthOf(e.date), () => []).add(e);
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: visible.isEmpty ? null : () => _export(visible, goals),
            icon: const Icon(Icons.ios_share_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: SearchField(
              controller: _search,
              hint: 'Pot, note or person',
              onChanged: (_) => setState(() {}),
            ),
          ),
          ChoiceChips<EntryFilter>(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            values: EntryFilter.values,
            selected: _filter,
            labelOf: (f) => f.label,
            onSelected: (f) => setState(() => _filter = f),
          ),
          Expanded(
            child: visible.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Nothing found',
                    actionLabel: 'Clear filters',
                    onAction: () => setState(() {
                      _search.clear();
                      _filter = EntryFilter.all;
                    }),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                    itemCount: months.length,
                    itemBuilder: (context, i) {
                      final MapEntry(key: month, value: entries) = months
                          .entries
                          .elementAt(i);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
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
                                    sumMoney(entries.map((e) => e.amount)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ListCard(
                            indent: 70,
                            children: [
                              for (final e in entries)
                                EntryTile(entry: e, goal: goals[e.goalId]),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

import 'package:mathsprint/core/core.dart';

import '../../domain/run.dart';
import '../train_context.dart';
import '../widgets/run_tile.dart';

/// All runs of the active player with a filter by type.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  RunKind? _kind;

  @override
  Widget build(BuildContext context) {
    final all = context.watchRuns;
    final kinds = {for (final r in all) r.kind};
    final runs = all.where((r) => _kind == null || r.kind == _kind).toList();
    final months = <String, List<Run>>{};
    for (final run in runs) {
      months.putIfAbsent(Fmt.pattern('MMMM y', run.at), () => []).add(run);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: all.isEmpty
          ? const EmptyState(
              icon: Icons.history_rounded,
              title: 'No runs yet',
              message: 'Finished runs are kept here with every answer.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                ChoiceChips<RunKind?>(
                  values: [
                    null,
                    for (final k in RunKind.values)
                      if (kinds.contains(k)) k,
                  ],
                  selected: _kind,
                  labelOf: (k) => k?.label ?? 'All',
                  onSelected: (k) => setState(() => _kind = k),
                ),
                if (runs.isEmpty)
                  EmptyState(
                    icon: Icons.filter_alt_off_rounded,
                    title: 'No runs of this type',
                    actionLabel: 'Clear filters',
                    onAction: () => setState(() => _kind = null),
                  ),
                for (final MapEntry(key: month, value: group)
                    in months.entries) ...[
                  SectionHeader('$month (${group.length})'),
                  Card(
                    child: Column(
                      children: [for (final run in group) RunTile(run: run)],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

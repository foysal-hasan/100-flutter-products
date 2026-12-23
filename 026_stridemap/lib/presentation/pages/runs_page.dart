import 'package:flutter/services.dart';
import 'package:stridemap/core/core.dart';

import '../../domain/run.dart';
import '../../domain/run_query.dart';
import '../../domain/run_stats.dart';
import '../widgets/run_card.dart';
import '../widgets/run_context.dart';
import 'run_filter_sheet.dart';
import 'run_form_page.dart';

class RunsPage extends StatefulWidget {
  const RunsPage({super.key});

  @override
  State<RunsPage> createState() => _RunsPageState();
}

class _RunsPageState extends State<RunsPage> {
  final _search = TextEditingController();
  RunQuery _query = const RunQuery();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _filter() async {
    final next = await context.sheet<RunQuery>(
      (_) => RunFilterSheet(query: _query),
    );
    if (next != null) setState(() => _query = next);
  }

  Future<void> _export(List<Run> runs) async {
    await Clipboard.setData(ClipboardData(text: runsToCsv(runs)));
    if (mounted) context.toast('${runs.length} runs copied as CSV');
  }

  void _clear() {
    _search.clear();
    setState(() => _query = const RunQuery());
  }

  @override
  Widget build(BuildContext context) {
    final results = _query.apply(context.runs);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Runs'),
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            icon: const Icon(Icons.table_chart_outlined),
            onPressed: results.isEmpty ? null : () => _export(results),
          ),
          IconButton(
            tooltip: 'Log a run',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push<void>(const RunFormPage.manual()),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: CollectionView<Run>(
        empty: EmptyState(
          icon: Icons.route_outlined,
          title: 'No runs yet',
          message: 'Start one from Today, or log a past run by hand.',
          actionLabel: 'Log a run',
          onAction: () => context.push<void>(const RunFormPage.manual()),
        ),
        builder: (context, _) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: SearchField(
                      controller: _search,
                      hint: 'Title or notes',
                      onChanged: (text) =>
                          setState(() => _query = _query.withText(text)),
                    ),
                  ),
                  Badge.count(
                    count: _query.filterCount,
                    isLabelVisible: _query.filterCount > 0,
                    child: IconButton.outlined(
                      tooltip: 'Filter and sort',
                      constraints: const BoxConstraints.tightFor(
                        width: 50,
                        height: 50,
                      ),
                      icon: const Icon(Icons.tune_rounded),
                      onPressed: _filter,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No runs match',
                      message: 'Try a shorter search or fewer filters.',
                      actionLabel: 'Clear filters',
                      onAction: _clear,
                    )
                  : _RunList(
                      runs: results,
                      byMonth: _query.sort == RunSort.newest,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RunList extends StatelessWidget {
  const _RunList({required this.runs, required this.byMonth});

  final List<Run> runs;
  final bool byMonth;

  @override
  Widget build(BuildContext context) {
    final unit = context.prefs.unit;
    final rows = <Object>[];
    DateTime? month;
    for (final run in runs) {
      final current = DateTime(run.startedAt.year, run.startedAt.month);
      if (byMonth && current != month) rows.add(month = current);
      rows.add(run);
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: rows.length,
      itemBuilder: (context, i) => switch (rows[i]) {
        final Run run => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: RunCard(run: run),
        ),
        final DateTime month => Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  Fmt.pattern('MMMM y', month),
                  style: context.text.titleMedium,
                ),
              ),
              Text(
                unit.distance(
                  totalKm(
                    runs.where(
                      (r) =>
                          r.startedAt.year == month.year &&
                          r.startedAt.month == month.month,
                    ),
                  ),
                ),
                style: context.text.labelLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        _ => const SizedBox(),
      },
    );
  }
}

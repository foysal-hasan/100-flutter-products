import 'package:metricly/core/core.dart';

import '../../domain/access.dart';
import '../../domain/library.dart';
import '../../domain/metric.dart';
import '../board.dart';
import '../widgets/metric_widgets.dart';
import '../widgets/query_view.dart';
import '../widgets/trend_painter.dart';
import 'explore_page.dart';
import 'report_form.dart';

/// Report name, headline value and a small trend.
class ReportCard extends StatelessWidget {
  const ReportCard(this.report, {super.key});

  final SavedReport report;

  @override
  Widget build(BuildContext context) {
    final data = QueryData(Board.watch(context), report.query);
    final value = data.valueIn(data.period);
    final split = data.split;
    return AppCard(
      onTap: () => context.push<void>(ReportPage(id: report.id)),
      child: Row(
        spacing: 14,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(report.name, style: context.text.titleMedium),
                Text(
                  report.query.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                Row(
                  spacing: 8,
                  children: [
                    Text(
                      report.query.metric.format(value),
                      style: context.text.titleMedium,
                    ),
                    if (data.before != null)
                      Delta(
                        report.query.metric,
                        change(value, data.valueIn(data.before!)),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 52,
              child: split
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 4,
                      children: [
                        for (final c in Channel.values)
                          LinearProgressIndicator(
                            value: value == 0
                                ? 0
                                : (data.valueIn(data.period, c) / value).clamp(
                                    0.0,
                                    1.0,
                                  ),
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(3),
                            color: channelColor(context, c),
                            backgroundColor: context.colors.outlineVariant,
                          ),
                      ],
                    )
                  : Spark(
                      [for (final p in data.lines.values.first) p.value],
                      color: context.colors.primary,
                      height: 52,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReportPage extends StatelessWidget {
  const ReportPage({super.key, required this.id});

  final String id;

  void _duplicate(BuildContext context, SavedReport report) {
    final board = Board.read(context);
    context
      ..store<SavedReport>(
        report.copyWith(
          id: newId(),
          name: '${report.name} (copy)',
          owner: board.myName,
          pinned: false,
        ),
        isNew: true,
        log: 'copied the report "${report.name}"',
      )
      ..toast('Copy saved under Workspace');
  }

  @override
  Widget build(BuildContext context) {
    final report = context.watch<CollectionCubit<SavedReport>>().byId(id);
    if (report == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.bookmark_remove_outlined,
          title: 'Report not found',
        ),
      );
    }
    final canEdit = Board.watch(context).can(Permission.editReports);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report'),
        actions: canEdit
            ? [
                IconButton(
                  tooltip: report.pinned ? 'Unpin' : 'Pin to overview',
                  isSelected: report.pinned,
                  onPressed: () => context.store<SavedReport>(
                    report.copyWith(pinned: !report.pinned),
                    isNew: false,
                    log:
                        '${report.pinned ? 'unpinned' : 'pinned'} '
                        '"${report.name}"',
                  ),
                  icon: const Icon(Icons.push_pin_outlined),
                  selectedIcon: const Icon(Icons.push_pin_rounded),
                ),
                PopupMenuButton<String>(
                  tooltip: 'More',
                  onSelected: (item) {
                    switch (item) {
                      case 'details':
                        context.sheet<void>(
                          (_) =>
                              ReportForm(query: report.query, report: report),
                        );
                      case 'query':
                        context.push<void>(ExplorePage(report: report));
                      case 'copy':
                        _duplicate(context, report);
                      default:
                        context
                          ..removeWithUndo<SavedReport>(
                            report,
                            'the report "${report.name}"',
                          )
                          ..pop<void>();
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'details',
                      child: Text('Name and note'),
                    ),
                    PopupMenuItem(value: 'query', child: Text('Change data')),
                    PopupMenuItem(value: 'copy', child: Text('Duplicate')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ]
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(report.name, style: context.text.headlineSmall),
          const SizedBox(height: 4),
          Text(
            '${report.query.summary} · by ${report.owner}',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (report.note.isNotEmpty) ...[
            const SizedBox(height: Gap.md),
            Text(report.note, style: context.text.bodyLarge),
          ],
          const SizedBox(height: Gap.lg),
          QueryView(report.query),
        ],
      ),
    );
  }
}

import 'package:flutter/services.dart';
import 'package:metricly/core/core.dart';

import '../../domain/access.dart';
import '../../domain/library.dart';
import '../../domain/metric.dart';
import '../../domain/period.dart';
import '../board.dart';
import '../widgets/query_view.dart';
import 'report_form.dart';

/// Free analysis: pick a metric, range, filters and split.
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, this.initial, this.report});

  final Query? initial;

  /// Saves back into this report instead of creating one.
  final SavedReport? report;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  late Query _query =
      widget.report?.query ??
      widget.initial ??
      Query(compare: Board.read(context).prefs.compare);

  void _set(Query next) => setState(() => _query = next);

  Future<void> _pickRange() async {
    final board = Board.read(context);
    final range = await showDateRangePicker(
      context: context,
      firstDate: board.firstDay,
      lastDate: board.lastDay,
      initialDateRange: DateTimeRange(
        start: _query.period(board.lastDay).start.isBefore(board.firstDay)
            ? board.firstDay
            : _query.period(board.lastDay).start,
        end: _query.period(board.lastDay).end,
      ),
    );
    if (range == null || !mounted) return;
    _set(_query.copyWith(custom: () => Period(range.start, range.end)));
  }

  Future<void> _copy() async {
    final data = QueryData(Board.read(context), _query);
    await Clipboard.setData(
      ClipboardData(
        text: seriesToCsv(_query.metric, data.lines, before: data.beforeLine),
      ),
    );
    if (mounted) context.toast('Table copied as CSV');
  }

  Future<void> _save() async {
    final old = widget.report;
    if (old != null) {
      context
        ..store<SavedReport>(
          old.copyWith(query: _query),
          isNew: false,
          log: 'changed the report "${old.name}"',
        )
        ..pop<void>()
        ..toast('Report updated');
      return;
    }
    await context.sheet<void>((_) => ReportForm(query: _query));
  }

  @override
  Widget build(BuildContext context) {
    final board = Board.watch(context);
    final q = _query;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.report == null ? 'Explore' : 'Edit report'),
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: _copy,
            icon: const Icon(Icons.file_download_outlined),
          ),
          if (board.can(Permission.editReports))
            IconButton(
              tooltip: 'Save report',
              onPressed: _save,
              icon: const Icon(Icons.bookmark_add_outlined),
            ),
        ],
      ),
      body: CollectionView<DailyStat>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 24),
          children: [
            _Filters(
              children: [
                _Menu<Metric>(
                  icon: q.metric.icon,
                  value: q.metric,
                  values: Metric.values,
                  labelOf: (m) => m.label,
                  tooltip: 'Metric',
                  onChanged: (m) => _set(q.copyWith(metric: m)),
                ),
                _Menu<int>(
                  icon: Icons.date_range_outlined,
                  value: q.custom == null ? q.days : 0,
                  values: const [7, 30, 90, 180, 365, 0],
                  labelOf: (d) => d == 0
                      ? q.custom == null
                            ? 'Custom range'
                            : q.custom!.label
                      : 'Last $d days',
                  tooltip: 'Date range',
                  onChanged: (d) => d == 0
                      ? _pickRange()
                      : _set(q.copyWith(days: d, custom: () => null)),
                ),
                _Menu<Channel?>(
                  value: q.channel,
                  values: const [null, ...Channel.values],
                  labelOf: (c) => c?.label ?? 'All channels',
                  tooltip: 'Channel',
                  onChanged: (c) => _set(q.copyWith(channel: () => c)),
                ),
                _Menu<Device?>(
                  value: q.device,
                  values: const [null, ...Device.values],
                  labelOf: (d) => d?.label ?? 'All devices',
                  tooltip: 'Device',
                  onChanged: (d) => _set(q.copyWith(device: () => d)),
                ),
                _Menu<Grain>(
                  value: q.grain,
                  values: Grain.values,
                  labelOf: (g) => g.label,
                  tooltip: 'Interval',
                  onChanged: (g) => _set(q.copyWith(grain: g)),
                ),
                _Menu<Compare>(
                  value: q.compare,
                  values: Compare.values,
                  labelOf: (c) => c.label,
                  tooltip: 'Compare with',
                  onChanged: (c) => _set(q.copyWith(compare: c)),
                ),
              ],
            ),
            SwitchListTile(
              title: const Text('One line per channel'),
              value: q.byChannel && q.channel == null,
              onChanged: q.channel == null
                  ? (v) => _set(q.copyWith(byChannel: v))
                  : null,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: QueryView(q),
            ),
          ],
        ),
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Wrap(spacing: 8, runSpacing: 8, children: children),
  );
}

class _Menu<T> extends StatelessWidget {
  const _Menu({
    required this.value,
    required this.values,
    required this.labelOf,
    required this.onChanged,
    required this.tooltip,
    this.icon,
  });

  final T value;
  final List<T> values;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;
  final String tooltip;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => PopupMenuButton<int>(
    tooltip: tooltip,
    initialValue: values.indexOf(value),
    onSelected: (i) => onChanged(values[i]),
    itemBuilder: (_) => [
      for (final (i, v) in values.indexed)
        PopupMenuItem(
          value: i,
          child: Text(
            labelOf(v),
            style: v == value
                ? context.text.titleSmall?.copyWith(
                    color: context.colors.primary,
                  )
                : context.text.bodyMedium,
          ),
        ),
    ],
    child: Container(
      padding: const EdgeInsets.fromLTRB(12, 9, 6, 9),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          if (icon != null) Icon(icon, size: 17, color: context.colors.primary),
          Flexible(
            child: Text(
              labelOf(value),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelLarge,
            ),
          ),
          Icon(
            Icons.arrow_drop_down_rounded,
            size: 20,
            color: context.colors.onSurfaceVariant,
          ),
        ],
      ),
    ),
  );
}

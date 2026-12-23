import 'package:timesheet_pro/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/project.dart';
import '../../domain/report.dart';
import '../../domain/time_entry.dart';
import '../../domain/week.dart';
import '../work_context.dart';
import 'client_page.dart';
import 'project_page.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  ReportPeriod _period = ReportPeriod.week;
  ReportGroup _group = ReportGroup.project;
  int _offset = 0;

  Future<void> _export(List<TimeEntry> entries) async {
    final csv = toCsv(
      entries,
      context.read<CollectionCubit<Project>>().items,
      context.read<CollectionCubit<Client>>().items,
    );
    await Clipboard.setData(ClipboardData(text: csv));
    if (mounted) {
      context.toast('${countLabel(entries.length, 'row')} copied as CSV');
    }
  }

  void _open(ReportRow row) {
    switch (_group) {
      case ReportGroup.project:
        context.push<void>(ProjectPage(projectId: row.id));
      case ReportGroup.client when row.id.isNotEmpty:
        context.push<void>(ClientPage(clientId: row.id));
      default:
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final now = DateTime.now();
    final all = context.all<TimeEntry>();
    final projects = context.all<Project>();
    final (from, to) = _period.range(now, _offset, firstDay: prefs.weekStart);
    final (beforeFrom, beforeTo) = _period.range(
      now,
      _offset - 1,
      firstDay: prefs.weekStart,
    );
    final entries = entriesBetween(all, from, to);
    final total = totalTime(entries);
    final change = total - totalTime(entriesBetween(all, beforeFrom, beforeTo));
    final rows = reportRows(
      entries,
      group: _group,
      projects: projects,
      clients: context.all<Client>(),
      rounding: prefs.rounding,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: entries.isEmpty ? null : () => _export(entries),
            icon: const Icon(Icons.table_view_outlined),
          ),
        ],
      ),
      body: CollectionView<TimeEntry>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            SegmentedButton<ReportPeriod>(
              showSelectedIcon: false,
              segments: [
                for (final p in ReportPeriod.values)
                  ButtonSegment(value: p, label: Text(p.label)),
              ],
              selected: {_period},
              onSelectionChanged: (s) => setState(() {
                _period = s.first;
                _offset = 0;
              }),
            ),
            Row(
              children: [
                IconButton(
                  tooltip: 'Earlier',
                  onPressed: () => setState(() => _offset--),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    _period == ReportPeriod.month
                        ? Fmt.pattern('MMMM y', from)
                        : '${Fmt.dayMonth(from)} – ${Fmt.date(addDays(to, -1))}',
                    textAlign: TextAlign.center,
                    style: context.text.titleSmall,
                  ),
                ),
                IconButton(
                  tooltip: 'Later',
                  onPressed: _offset == 0
                      ? null
                      : () => setState(() => _offset++),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(formatHours(total), style: context.text.headlineLarge),
                  Text(
                    change == Duration.zero
                        ? 'Same as the previous ${_period.label.toLowerCase()}'
                        : '${formatHours(change.abs())} '
                              '${change.isNegative ? 'less' : 'more'} than the '
                              'previous ${_period.label.toLowerCase()}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 18),
                  BarChart(
                    height: 150,
                    format: (v) => v == 0 ? '' : v.toStringAsFixed(1),
                    points: _points(entries, from, to),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: StatTile(
                    label: 'Billable value',
                    value: context.money(context.earned(entries)),
                    icon: Icons.payments_outlined,
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Billable share',
                    value: Fmt.percent(billableShare(entries, projects)),
                    icon: Icons.pie_chart_outline_rounded,
                    color: const Color(0xFFCA8A04),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ChoiceChips<ReportGroup>(
              values: ReportGroup.values,
              selected: _group,
              labelOf: (g) => 'By ${g.label.toLowerCase()}',
              onSelected: (g) => setState(() => _group = g),
            ),
            const SizedBox(height: 14),
            if (rows.isEmpty)
              const AppCard(child: Text('No time logged in this period')),
            for (final row in rows)
              _ShareRow(
                row: row,
                share: row.time.inSeconds / total.inSeconds,
                onTap: _group == ReportGroup.task ? null : () => _open(row),
              ),
          ],
        ),
      ),
    );
  }

  /// Days of a week, weeks of a month or months of a quarter.
  List<ChartPoint> _points(
    List<TimeEntry> entries,
    DateTime from,
    DateTime to,
  ) {
    double hours(DateTime a, DateTime b) =>
        totalTime(entriesBetween(entries, a, b)).inMinutes / 60;
    switch (_period) {
      case ReportPeriod.week:
        return [
          for (final (i, h) in hoursByDay(entries, from).indexed)
            ChartPoint(Fmt.pattern('EEE', addDays(from, i)), h),
        ];
      case ReportPeriod.month:
        return [
          for (var day = from; day.isBefore(to); day = addDays(day, 7))
            ChartPoint(
              '${day.day}–${addDays(day, 7).isBefore(to) ? addDays(day, 6).day : addDays(to, -1).day}',
              hours(day, addDays(day, 7)),
            ),
        ];
      case ReportPeriod.quarter:
        return [
          for (var i = 0; i < 3; i++)
            ChartPoint(
              Fmt.pattern('MMM', DateTime(from.year, from.month + i)),
              hours(
                DateTime(from.year, from.month + i),
                DateTime(from.year, from.month + i + 1),
              ),
            ),
        ];
    }
  }
}

class _ShareRow extends StatelessWidget {
  const _ShareRow({
    required this.row,
    required this.share,
    required this.onTap,
  });

  final ReportRow row;
  final double share;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(8),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      child: Column(
        spacing: 7,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  row.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
              ),
              Text(formatHours(row.time), style: context.text.titleSmall),
              SizedBox(
                width: 96,
                child: Text(
                  row.cents == 0 ? '–' : context.money(row.cents),
                  textAlign: TextAlign.end,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          LinearProgressIndicator(
            value: share,
            minHeight: 7,
            borderRadius: BorderRadius.circular(4),
            color: Color(row.color),
            backgroundColor: Color(row.color).withValues(alpha: 0.12),
          ),
        ],
      ),
    ),
  );
}

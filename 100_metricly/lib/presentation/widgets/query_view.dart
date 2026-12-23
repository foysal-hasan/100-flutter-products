import 'package:metricly/core/core.dart';

import '../../domain/library.dart';
import '../../domain/metric.dart';
import '../../domain/period.dart';
import '../board.dart';
import 'metric_widgets.dart';
import 'trend_chart.dart';

/// Values behind a [Query].
class QueryData {
  QueryData(this.board, this.query);

  final Board board;
  final Query query;

  late final Period period = query.period(board.lastDay);

  /// Null when switched off or when the data does not reach back that far.
  late final Period? before = () {
    final p = query.compare.of(period);
    return p == null || p.start.isBefore(board.firstDay) ? null : p;
  }();

  bool get split => query.byChannel && query.channel == null;

  late final Map<String, List<Point>> lines = split
      ? {for (final c in Channel.values) c.label: _line(period, c)}
      : {query.metric.label: _line(period, query.channel)};

  late final List<Point>? beforeLine = before == null || split
      ? null
      : _line(before!, query.channel);

  List<Point> _line(Period p, Channel? channel) => board.line(
    query.metric,
    p,
    channel: channel,
    device: query.device,
    grain: query.grain,
  );

  double valueIn(Period p, [Channel? channel]) => total(
    inPeriod(
      board.stats,
      p,
      channel: channel ?? query.channel,
      device: query.device,
    ),
    query.metric,
  );
}

/// Headline, chart and table of a query.
class QueryView extends StatelessWidget {
  const QueryView(this.query, {super.key});

  final Query query;

  @override
  Widget build(BuildContext context) {
    final data = QueryData(Board.watch(context), query);
    final metric = query.metric;
    final value = data.valueIn(data.period);
    final before = data.before;
    final cut = query.compare != Compare.none && before == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(metric.label, style: context.text.bodyMedium),
              Row(
                spacing: 10,
                children: [
                  Flexible(
                    child: FittedBox(
                      child: Text(
                        metric.format(value),
                        style: context.text.headlineMedium,
                      ),
                    ),
                  ),
                  if (before != null)
                    Delta(metric, change(value, data.valueIn(before))),
                ],
              ),
              Text(
                [
                  data.period.label,
                  if (cut) 'no earlier data to compare',
                  if (query.grain != Grain.day)
                    'chart shows whole ${query.grain == Grain.week ? 'weeks' : 'months'}',
                ].join(', '),
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Gap.md),
              TrendChart(
                key: ValueKey(query),
                metric: metric,
                grain: query.grain,
                height: 200,
                notes: context.watch<CollectionCubit<Annotation>>().items,
                before: data.beforeLine,
                lines: [
                  for (final (i, MapEntry(:key, :value))
                      in data.lines.entries.indexed)
                    ChartLine(
                      data.split ? key : 'now',
                      data.split
                          ? channelColor(context, Channel.values[i])
                          : context.colors.primary,
                      value,
                    ),
                ],
              ),
            ],
          ),
        ),
        if (query.channel == null) ...[
          const SectionHeader('By channel'),
          _ChannelTable(data),
        ],
        const SectionHeader('Table'),
        _ValueTable(data),
      ],
    );
  }
}

class _ChannelTable extends StatelessWidget {
  const _ChannelTable(this.data);

  final QueryData data;

  @override
  Widget build(BuildContext context) {
    final metric = data.query.metric;
    final values = {
      for (final c in Channel.values) c: data.valueIn(data.period, c),
    };
    final top = values.values.reduce((a, b) => a > b ? a : b);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            for (final MapEntry(key: c, :value) in values.entries)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                child: Column(
                  spacing: 7,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(c.label)),
                        if (data.before != null)
                          Delta(
                            metric,
                            change(value, data.valueIn(data.before!, c)),
                          ),
                        SizedBox(
                          width: 92,
                          child: Text(
                            metric.format(value),
                            textAlign: TextAlign.end,
                            style: context.text.titleSmall,
                          ),
                        ),
                      ],
                    ),
                    LinearProgressIndicator(
                      value: top == 0 ? 0 : value / top,
                      minHeight: 7,
                      borderRadius: BorderRadius.circular(4),
                      color: channelColor(context, c),
                      backgroundColor: context.colors.outlineVariant,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ValueTable extends StatefulWidget {
  const _ValueTable(this.data);

  final QueryData data;

  @override
  State<_ValueTable> createState() => _ValueTableState();
}

class _ValueTableState extends State<_ValueTable> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final metric = data.query.metric;
    final first = data.lines.values.first;
    final before = data.beforeLine;
    final indexes = [for (var i = first.length - 1; i >= 0; i--) i];
    final shown = _all ? indexes : indexes.take(7).toList();
    final muted = context.text.labelSmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    Widget row(String date, List<String> cells, TextStyle? style) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text(date, style: style)),
          for (final c in cells)
            Expanded(
              flex: 2,
              child: Text(
                c,
                maxLines: 1,
                textAlign: TextAlign.end,
                style: style,
              ),
            ),
        ],
      ),
    );
    return Card(
      child: Column(
        children: [
          row('Date', [
            ...data.split ? data.lines.keys : ['Now'],
            if (before != null) 'Before',
          ], muted),
          const Divider(),
          for (final i in shown)
            row(
              data.query.grain == Grain.month
                  ? Fmt.pattern('MMM y', first[i].date)
                  : Fmt.pattern('d MMM', first[i].date),
              [
                for (final l in data.lines.values)
                  data.split
                      ? metric.short(l[i].value)
                      : metric.format(l[i].value),
                if (before != null)
                  i < before.length ? metric.format(before[i].value) : '-',
              ],
              context.text.bodySmall,
            ),
          if (indexes.length > 7)
            TextButton(
              onPressed: () => setState(() => _all = !_all),
              child: Text(_all ? 'Show less' : 'Show all ${indexes.length}'),
            ),
        ],
      ),
    );
  }
}

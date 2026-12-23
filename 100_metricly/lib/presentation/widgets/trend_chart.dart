import 'dart:math' as math;

import 'package:metricly/core/core.dart';

import '../../domain/library.dart';
import '../../domain/metric.dart';
import '../../domain/period.dart';
import 'trend_painter.dart';

class ChartLine {
  const ChartLine(this.label, this.color, this.points);

  final String label;
  final Color color;
  final List<Point> points;
}

/// Line chart with axis, optional earlier period, notes and a readout. Touch or
/// drag to move the crosshair; the readout sits above the plot so nothing is
/// covered.
class TrendChart extends StatefulWidget {
  const TrendChart({
    super.key,
    required this.metric,
    required this.lines,
    this.before,
    this.notes = const [],
    this.forecast = const [],
    this.grain = Grain.day,
    this.height = 190,
  });

  final Metric metric;
  final List<ChartLine> lines;

  /// Earlier period, matched to the first line by position.
  final List<Point>? before;
  final List<Annotation> notes;

  /// Expected values that continue the first line.
  final List<Point> forecast;
  final Grain grain;
  final double height;

  @override
  State<TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<TrendChart> {
  int? _index;

  static const _axis = 44.0;

  List<Point> get _first => widget.lines.first.points;

  int get _count => _first.length + widget.forecast.length;

  void _touch(double x, double width) {
    if (_count < 2) return;
    final share = ((x - _axis) / (width - _axis)).clamp(0.0, 1.0);
    setState(() => _index = (share * (_count - 1)).round());
  }

  String _dateLabel(DateTime d) => switch (widget.grain) {
    Grain.day => Fmt.weekday(d),
    Grain.week => 'Week of ${Fmt.dayMonth(d)}',
    Grain.month => Fmt.pattern('MMMM y', d),
  };

  @override
  Widget build(BuildContext context) {
    if (_first.length < 2) {
      return SizedBox(
        height: widget.height,
        child: const Center(child: Text('Choose a longer range')),
      );
    }
    final index = _index == null ? null : math.min(_index!, _count - 1);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final values = [
      for (final l in widget.lines) ...l.points.map((p) => p.value),
      ...?widget.before?.map((p) => p.value),
      ...widget.forecast.map((p) => p.value),
    ];
    final scale = AxisScale.of(values);
    final notes = {
      for (final n in widget.notes)
        if (_first.indexWhere((p) => !p.date.isAfter(n.date)) >= 0)
          if (_first.lastIndexWhere((p) => !p.date.isAfter(n.date)) case final i
              when i >= 0)
            i: n,
    };
    final note = index == null ? null : notes[index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Readout(
          chart: widget,
          index: index,
          date: index == null
              ? null
              : _dateLabel(
                  index < _first.length
                      ? _first[index].date
                      : widget.forecast[index - _first.length].date,
                ),
          note: note?.text,
        ),
        const SizedBox(height: Gap.sm),
        LayoutBuilder(
          builder: (context, box) => Semantics(
            label:
                '${widget.metric.label} chart from '
                '${Fmt.date(_first.first.date)} to '
                '${Fmt.date(_first.last.date)}, ending at '
                '${widget.metric.format(_first.last.value)}',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _touch(d.localPosition.dx, box.maxWidth),
              onHorizontalDragUpdate: (d) =>
                  _touch(d.localPosition.dx, box.maxWidth),
              child: MouseRegion(
                onHover: (e) => _touch(e.localPosition.dx, box.maxWidth),
                onExit: (_) => setState(() => _index = null),
                child: CustomPaint(
                  size: Size(box.maxWidth, widget.height),
                  painter: TrendPainter(
                    lines: widget.lines,
                    before: widget.before ?? const [],
                    forecast: widget.forecast,
                    notes: notes.keys.toList(),
                    scale: scale,
                    index: index,
                    axisWidth: _axis,
                    labelOf: widget.metric.short,
                    label: context.text.labelSmall!.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                    grid: context.colors.outlineVariant,
                    ink: context.colors.onSurface,
                    faded: context.colors.onSurfaceVariant,
                    surface: context.colors.surfaceContainerLow,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: _axis),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(Fmt.dayMonth(_first.first.date), style: muted),
              Text(
                Fmt.dayMonth(
                  widget.forecast.isEmpty
                      ? _first.last.date
                      : widget.forecast.last.date,
                ),
                style: muted,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Legend that turns into exact values while the crosshair is active.
class _Readout extends StatelessWidget {
  const _Readout({
    required this.chart,
    required this.index,
    required this.date,
    required this.note,
  });

  final TrendChart chart;
  final int? index;
  final String? date;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final i = index;
    final before = chart.before;
    final length = chart.lines.first.points.length;
    final inForecast = i != null && i >= length;
    String text(String label, List<Point> points, [int? at]) =>
        at == null || at >= points.length
        ? label
        : '${chart.metric.format(points[at].value)} $label';
    final keys = [
      if (inForecast)
        _Key(
          chart.lines.first.color,
          text('expected', chart.forecast, i - length),
        )
      else ...[
        for (final l in chart.lines) _Key(l.color, text(l.label, l.points, i)),
        if (before != null)
          _Key(
            context.colors.onSurfaceVariant,
            text('before', before, i),
            dashed: true,
          ),
        if (chart.forecast.isNotEmpty && i == null)
          _Key(chart.lines.first.color, 'expected', dashed: true),
      ],
    ];
    return SizedBox(
      height: chart.lines.length > 2 ? 62 : 42,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            date == null
                ? 'Touch the chart for daily values'
                : note == null
                ? date!
                : '$date · $note',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: date == null
                ? context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  )
                : context.text.labelLarge,
          ),
          Flexible(
            child: Wrap(
              spacing: 14,
              runSpacing: 2,
              clipBehavior: Clip.hardEdge,
              children: keys,
            ),
          ),
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key(this.color, this.text, {this.dashed = false});

  final Color color;
  final String text;
  final bool dashed;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      if (dashed)
        Row(
          spacing: 3,
          children: [
            for (var i = 0; i < 2; i++)
              Container(width: 6, height: 2.5, color: color),
          ],
        )
      else
        Container(
          width: 15,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      Text(text, style: context.text.labelMedium),
    ],
  );
}

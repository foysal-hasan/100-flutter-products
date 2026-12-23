import 'dart:math' as math;

import 'package:medimate/core/core.dart';

import '../../domain/care.dart';
import '../widgets/care_style.dart';
import '../widgets/fields.dart';
import '../widgets/layout.dart';
import '../widgets/med_context.dart';
import 'measure_form_sheet.dart';

class MeasurePage extends StatelessWidget {
  const MeasurePage({super.key, required this.kind});

  final MeasureKind kind;

  @override
  Widget build(BuildContext context) {
    final readings = readingsOf(
      context.measurements,
      kind,
      context.prefs.personId,
    );
    final color = measureColor(kind);
    return Scaffold(
      appBar: AppBar(title: Text(kind.label)),
      bottomNavigationBar: BottomAction(
        label: 'Add reading',
        icon: Icons.add_rounded,
        onPressed: () =>
            context.sheet<void>((_) => MeasureFormSheet(kind: kind)),
      ),
      body: readings.isEmpty
          ? EmptyState(
              icon: measureIcon(kind),
              title: 'No readings',
              message: 'Add the first one to start a chart.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      readings.first.display,
                      style: context.text.displayMedium,
                    ),
                    const SizedBox(width: 8),
                    Text(kind.unit, style: context.text.titleMedium),
                  ],
                ),
                Text(
                  '${Fmt.weekday(readings.first.at)} at ${context.prefs.clockOf(readings.first.at)}',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                _Trend(readings: readings, color: color),
                const SectionHeader('All readings'),
                Card(
                  child: Column(
                    children: [
                      for (final (i, reading) in readings.indexed) ...[
                        if (i > 0) const Divider(indent: 16),
                        _ReadingTile(reading: reading),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _Trend extends StatelessWidget {
  const _Trend({required this.readings, required this.color});

  final List<Measurement> readings;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final kind = readings.first.kind;
    final ordered = readings.reversed.toList();
    final seconds = [for (final m in ordered) ?m.secondValue];
    String range(Iterable<double> values) {
      final low = values.reduce(math.min).toStringAsFixed(kind.decimals);
      final high = values.reduce(math.max).toStringAsFixed(kind.decimals);
      return '$low to $high';
    }

    String average(Iterable<double> values) =>
        (values.reduce((a, b) => a + b) / values.length).toStringAsFixed(
          kind.decimals,
        );
    final first = ordered.map((m) => m.value);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MetricGrid(
            columns: 2,
            metrics: [
              Metric(
                label: 'Average of ${readings.length}',
                value: seconds.isEmpty
                    ? average(first)
                    : '${average(first)}/${average(seconds)}',
              ),
              Metric(
                label: seconds.isEmpty ? 'Range' : 'Upper value range',
                value: range(first),
              ),
            ],
          ),
          if (ordered.length > 1) ...[
            const SizedBox(height: 18),
            LineChart(
              height: 130,
              color: color,
              values: first.toList(),
              labels: seconds.isEmpty
                  ? [
                      Fmt.dayMonth(ordered.first.at),
                      Fmt.dayMonth(ordered.last.at),
                    ]
                  : const [],
            ),
            if (seconds.length > 1) ...[
              const SizedBox(height: 12),
              LineChart(
                height: 90,
                color: color.withValues(alpha: 0.55),
                values: seconds,
                labels: [
                  Fmt.dayMonth(ordered.first.at),
                  Fmt.dayMonth(ordered.last.at),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _ReadingTile extends StatelessWidget {
  const _ReadingTile({required this.reading});

  final Measurement reading;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(
      '${reading.display} ${reading.kind.unit}',
      style: context.text.titleMedium,
    ),
    subtitle: Text(
      [
        '${Fmt.weekday(reading.at)}, ${context.prefs.clockOf(reading.at)}',
        if (reading.note.isNotEmpty) reading.note,
      ].join('  ·  '),
    ),
    trailing: IconButton(
      tooltip: 'Delete reading',
      icon: const Icon(Icons.delete_outline_rounded, size: 20),
      onPressed: () =>
          context.removeWithUndo<Measurement>(reading, 'Reading deleted'),
    ),
    onTap: () => context.sheet<void>(
      (_) => MeasureFormSheet(kind: reading.kind, reading: reading),
    ),
  );
}

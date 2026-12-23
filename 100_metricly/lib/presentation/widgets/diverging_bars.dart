import 'dart:math' as math;

import 'package:metricly/core/core.dart';

import '../../domain/insight.dart';
import '../../domain/metric.dart';
import 'tone.dart';

/// Contribution of each channel to a change: gains right, losses left.
class DivergingBars extends StatelessWidget {
  const DivergingBars({super.key, required this.metric, required this.drivers});

  final Metric metric;
  final List<Driver> drivers;

  @override
  Widget build(BuildContext context) {
    final max = drivers.fold<double>(
      1e-9,
      (m, d) => math.max(m, d.delta.abs()),
    );
    final sum = drivers.fold<double>(0, (s, d) => s + d.delta);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        Text(
          '${_signed(sum)} against the period before',
          style: context.text.titleSmall,
        ),
        for (final d in drivers)
          Semantics(
            label: '${d.label} ${_signed(d.delta)}',
            excludeSemantics: true,
            child: Column(
              spacing: 6,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(d.label, style: context.text.bodyMedium),
                    ),
                    Text(_signed(d.delta), style: context.text.titleSmall),
                  ],
                ),
                Row(
                  children: [
                    for (final left in [true, false])
                      Expanded(
                        child: Align(
                          alignment: left
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: (d.delta < 0) == left
                                ? d.delta.abs() / max
                                : 0,
                            child: Container(
                              height: 10,
                              decoration: BoxDecoration(
                                color: _color(context, d.delta),
                                borderRadius: left
                                    ? const BorderRadius.horizontal(
                                        left: Radius.circular(4),
                                      )
                                    : const BorderRadius.horizontal(
                                        right: Radius.circular(4),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  Color _color(BuildContext context, double delta) => context.tone(
    (delta > 0) != metric.lowerIsBetter
        ? const Color(0xFF15803D)
        : const Color(0xFFDC2626),
  );

  String _signed(double v) => '${v >= 0 ? '+' : '-'}${metric.format(v.abs())}';
}

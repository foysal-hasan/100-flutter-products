import 'package:habitloop/core/core.dart';

import '../../domain/schedule.dart';

/// Sixteen weeks of days, one column per week. [valueOf] returns 0 to 1, or
/// null for days that do not count.
class Heatmap extends StatelessWidget {
  const Heatmap({
    super.key,
    required this.valueOf,
    required this.color,
    required this.today,
  });

  final double? Function(DateTime day) valueOf;
  final Color color;
  final DateTime today;

  static const _weeks = 16;

  @override
  Widget build(BuildContext context) {
    final start = addDays(weekOf(today), -(_weeks - 1) * 7);
    return Semantics(
      label: 'Last $_weeks weeks',
      child: Row(
        children: [
          for (var w = 0; w < _weeks; w++)
            Expanded(
              child: Column(
                children: [
                  for (var d = 0; d < 7; d++)
                    _HeatCell(
                      day: addDays(start, w * 7 + d),
                      today: today,
                      valueOf: valueOf,
                      color: color,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _HeatCell extends StatelessWidget {
  const _HeatCell({
    required this.day,
    required this.today,
    required this.valueOf,
    required this.color,
  });

  final DateTime day;
  final DateTime today;
  final double? Function(DateTime day) valueOf;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final future = day.isAfter(today);
    final value = future ? null : valueOf(day);
    return Tooltip(
      message: value == null
          ? Fmt.dayMonth(day)
          : '${Fmt.dayMonth(day)}: ${Fmt.percent(value)}',
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          margin: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(
            color: future
                ? null
                : value == null
                ? context.colors.outlineVariant.withValues(alpha: 0.5)
                : color.withValues(alpha: 0.14 + value * 0.86),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:helpdesk/core/core.dart';

/// Paired daily bars of created and solved tickets.
class VolumeChart extends StatelessWidget {
  const VolumeChart(this.days, {super.key});

  final List<(DateTime, int, int)> days;

  static const _solved = Color(0xFF15803D);

  @override
  Widget build(BuildContext context) {
    final max = days.fold(1, (m, d) => math.max(m, math.max(d.$2, d.$3)));
    final every = (days.length / 7).ceil();
    final muted = context.text.labelSmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Gap.md,
      children: [
        Row(
          spacing: Gap.lg,
          children: [
            _Key(context.colors.primary, 'Created'),
            const _Key(_solved, 'Solved'),
            const Spacer(),
            Text('peak $max a day', style: muted),
          ],
        ),
        SizedBox(
          height: 120,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (day, created, solved) in days)
                Expanded(
                  child: Semantics(
                    label:
                        '${Fmt.dayMonth(day)}: $created created, '
                        '$solved solved',
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 1.5,
                      children: [
                        _Bar(
                          created / max,
                          context.colors.primary,
                          days.length,
                        ),
                        _Bar(solved / max, _solved, days.length),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        Row(
          children: [
            for (final (i, (day, _, _)) in days.indexed)
              if (i % every == 0)
                Expanded(
                  flex: math.min(every, days.length - i),
                  child: Text(
                    Fmt.pattern(days.length <= 7 ? 'EEE' : 'd/M', day),
                    maxLines: 1,
                    textAlign: days.length <= 7
                        ? TextAlign.center
                        : TextAlign.start,
                    style: muted,
                  ),
                ),
          ],
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar(this.share, this.color, this.count);

  final double share;
  final Color color;
  final int count;

  @override
  Widget build(BuildContext context) => Container(
    width: count <= 7
        ? 13
        : count <= 14
        ? 7
        : 3,
    height: math.max(3, share * 118),
    decoration: BoxDecoration(
      color: share == 0 ? color.withValues(alpha: 0.25) : color,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
    ),
  );
}

class _Key extends StatelessWidget {
  const _Key(this.color, this.label);

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      Text(label, style: context.text.labelMedium),
    ],
  );
}

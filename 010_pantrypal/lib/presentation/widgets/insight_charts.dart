import 'dart:math' as math;

import 'package:pantrypal/core/core.dart';

import '../../domain/insights.dart';
import '../formatting.dart';

/// Headline number: share of food that was eaten.
class WasteCard extends StatelessWidget {
  const WasteCard({super.key, required this.data});

  final PantryInsights data;

  @override
  Widget build(BuildContext context) {
    final ink = context.colors.onPrimary;
    final eaten = 1 - data.wasteRate;
    return AppCard(
      color: context.colors.primary,
      padding: const EdgeInsets.all(20),
      child: Row(
        spacing: 20,
        children: [
          ProgressRing(
            size: 98,
            thickness: 11,
            color: ink,
            value: eaten,
            child: Text(
              Fmt.percent(eaten),
              style: context.text.titleLarge?.copyWith(color: ink),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  'of your food gets eaten',
                  style: context.text.titleMedium?.copyWith(color: ink),
                ),
                Text(
                  '${context.money(data.wastedTotal)} thrown away in '
                  '${data.months.length} months. '
                  '${countLabel(data.daysWithoutWaste, 'day')} without waste.',
                  style: context.text.bodyMedium?.copyWith(color: ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Two bars per month on a shared scale, with a legend.
class MonthsChart extends StatelessWidget {
  const MonthsChart({super.key, required this.months});

  final List<MonthTotals> months;

  @override
  Widget build(BuildContext context) {
    final max = months.fold(
      1,
      (m, month) => math.max(m, math.max(month.bought, month.wasted)),
    );
    final waste = freshnessWaste;
    return AppCard(
      child: Column(
        children: [
          Row(
            spacing: Gap.lg,
            children: [
              _Legend(color: context.colors.primary, label: 'Bought'),
              _Legend(color: waste, label: 'Thrown away'),
            ],
          ),
          const SizedBox(height: Gap.lg),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final m in months)
                  Expanded(
                    child: Semantics(
                      label:
                          '${Fmt.pattern('MMMM', m.month)}: bought '
                          '${context.money(m.bought)}, thrown away '
                          '${context.money(m.wasted)}',
                      excludeSemantics: true,
                      child: Column(
                        children: [
                          FittedBox(
                            child: Text(
                              context.money(m.bought, whole: true),
                              style: context.text.labelSmall,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 3,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                _Bar(
                                  share: m.bought / max,
                                  color: context.colors.primary,
                                ),
                                _Bar(share: m.wasted / max, color: waste),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            Fmt.pattern('MMM', m.month),
                            style: context.text.labelSmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const freshnessWaste = Color(0xFFD64545);
}

class _Bar extends StatelessWidget {
  const _Bar({required this.share, required this.color});

  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    heightFactor: share.clamp(0.015, 1.0),
    child: Container(
      width: 13,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Container(
        width: 11,
        height: 11,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      Text(label, style: context.text.labelMedium),
    ],
  );
}

/// Labelled horizontal bar. [share] is 0 to 1.
class ShareBar extends StatelessWidget {
  const ShareBar({
    super.key,
    required this.label,
    required this.value,
    required this.share,
  });

  final String label;
  final String value;
  final double share;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 5,
    children: [
      Row(
        children: [
          Expanded(child: Text(label, style: context.text.titleSmall)),
          Text(value, style: context.text.titleSmall),
        ],
      ),
      LinearProgressIndicator(
        minHeight: 7,
        borderRadius: BorderRadius.circular(7),
        color: MonthsChart.freshnessWaste,
        backgroundColor: context.colors.outlineVariant,
        value: share.clamp(0.0, 1.0),
      ),
    ],
  );
}

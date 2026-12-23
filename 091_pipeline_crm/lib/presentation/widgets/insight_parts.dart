import 'package:pipeline_crm/core/core.dart';

import '../../domain/deal.dart';
import '../../domain/forecast.dart';
import '../cubits/preferences_cubit.dart';
import 'stage_color.dart';

/// Stacked monthly bars: won value below, weighted open value above.
class ForecastChart extends StatelessWidget {
  const ForecastChart(this.months, {super.key});

  final List<ForecastMonth> months;

  @override
  Widget build(BuildContext context) {
    final max = months.fold<double>(1, (m, e) => e.total > m ? e.total : m);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 170,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              for (final m in months)
                Expanded(
                  child: Column(
                    children: [
                      FittedBox(
                        child: Text(
                          Fmt.compact(m.total),
                          style: context.text.labelMedium,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, box) {
                            final won = box.maxHeight * m.won / max;
                            final open = box.maxHeight * m.weighted / max;
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (open > 2)
                                  _Block(open - 2, context.colors.primary),
                                if (open > 2) const SizedBox(height: 2),
                                if (won > 0) _Block(won, DealStage.won.color),
                                if (won == 0 && open <= 2)
                                  _Block(3, context.colors.outlineVariant),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        Fmt.pattern('MMM', m.month),
                        style: context.text.labelMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            Legend('Won', DealStage.won.color),
            Legend('Open, weighted by stage', context.colors.primary),
          ],
        ),
      ],
    );
  }
}

class _Block extends StatelessWidget {
  const _Block(this.height, this.color);

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(4),
    ),
  );
}

class Legend extends StatelessWidget {
  const Legend(this.label, this.color, {super.key, this.value});

  final String label;
  final Color color;
  final String? value;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: value == null ? MainAxisSize.min : MainAxisSize.max,
    spacing: 8,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      Flexible(
        fit: value == null ? FlexFit.loose : FlexFit.tight,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall,
        ),
      ),
      if (value != null) Text(value!, style: context.text.labelLarge),
    ],
  );
}

class ShareRow extends StatelessWidget {
  const ShareRow({
    super.key,
    required this.label,
    required this.value,
    required this.share,
    required this.color,
  });

  final String label;
  final String value;
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 6,
    children: [
      Row(
        children: [
          Expanded(child: Text(label, style: context.text.bodyMedium)),
          Text(value, style: context.text.titleSmall),
        ],
      ),
      LinearProgressIndicator(
        value: share.clamp(0.0, 1.0),
        minHeight: 8,
        borderRadius: BorderRadius.circular(4),
        color: color,
        backgroundColor: color.withValues(alpha: 0.14),
      ),
    ],
  );
}

class LossChart extends StatelessWidget {
  const LossChart(this.losses, {super.key});

  final List<(LossReason, double)> losses;

  static const _colors = [
    Color(0xFFDC2626),
    Color(0xFFD97706),
    Color(0xFF7C3AED),
    Color(0xFF0284C7),
    Color(0xFF64748B),
  ];

  @override
  Widget build(BuildContext context) {
    final total = losses.fold<double>(0, (sum, e) => sum + e.$2);
    return Row(
      spacing: 18,
      children: [
        DonutChart(
          size: 112,
          thickness: 16,
          points: [
            for (final (i, (reason, value)) in losses.indexed)
              ChartPoint(reason.label, value, color: _colors[i]),
          ],
          center: Text(Fmt.compact(total), style: context.text.titleMedium),
        ),
        Expanded(
          child: Column(
            spacing: 10,
            children: [
              for (final (i, (reason, value)) in losses.indexed)
                Legend(reason.label, _colors[i], value: context.money(value)),
            ],
          ),
        ),
      ],
    );
  }
}

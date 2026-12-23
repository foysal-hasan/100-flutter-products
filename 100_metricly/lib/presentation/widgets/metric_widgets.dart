import 'package:metricly/core/core.dart';

import '../../domain/library.dart';
import '../../domain/metric.dart';
import '../../domain/period.dart';
import '../board.dart';
import '../pages/goals_page.dart';
import '../pages/metric_page.dart';
import 'tone.dart';
import 'trend_painter.dart';

/// Arrow and percentage, green when the move is good for the metric.
class Delta extends StatelessWidget {
  const Delta(this.metric, this.value, {super.key});

  final Metric metric;
  final double? value;

  @override
  Widget build(BuildContext context) {
    final v = value;
    final flat = v == null || v.abs() < 0.0005;
    final good = !flat && (v > 0) != metric.lowerIsBetter;
    final color = flat
        ? context.colors.onSurfaceVariant
        : context.tone(
            good ? const Color(0xFF15803D) : const Color(0xFFDC2626),
          );
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        if (!flat)
          Icon(
            v > 0 ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            size: 14,
            color: color,
          ),
        Text(
          v != null && flat ? '0.0%' : changeText(v),
          style: context.text.labelMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class KpiCard extends StatelessWidget {
  const KpiCard(this.metric, {super.key, required this.period, this.before});

  final Metric metric;
  final Period period;
  final Period? before;

  @override
  Widget build(BuildContext context) {
    final board = Board.watch(context);
    final value = total(inPeriod(board.stats, period), metric);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      onTap: () => context.push<void>(MetricPage(metric: metric)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            metric.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            child: Text(metric.format(value), style: context.text.titleLarge),
          ),
          if (before != null)
            Delta(
              metric,
              change(value, total(inPeriod(board.stats, before!), metric)),
            ),
          const Spacer(),
          Spark([
            for (final p in board.line(metric, period)) p.value,
          ], color: context.colors.primary),
        ],
      ),
    );
  }
}

/// Goal with progress so far and where it is heading.
class GoalCard extends StatelessWidget {
  const GoalCard(this.goal, {super.key, this.onTap});

  final Goal goal;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final board = Board.watch(context);
    final p = goal.progress(board.stats, board.lastDay);
    final color = context.tone(p.state.color);
    final projected = (p.projected / p.target).clamp(0.0, 1.0);
    return AppCard(
      onTap: onTap ?? () => context.push<void>(const GoalsPage()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${goal.channel == null ? '' : '${goal.channel!.label}: '}'
                  '${goal.metric.label}',
                  style: context.text.titleMedium,
                ),
              ),
              Pill(p.state.label, color: color),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: 6,
            children: [
              Text(goal.metric.format(p.value), style: context.text.titleLarge),
              Expanded(
                child: Text(
                  'of ${goal.metric.format(p.target)} '
                  '${goal.span.label.toLowerCase()}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall,
                ),
              ),
            ],
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: SizedBox(
              height: 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: context.colors.outlineVariant),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: projected,
                    child: ColoredBox(color: color.withValues(alpha: 0.35)),
                  ),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: p.share.clamp(0.0, 1.0),
                    child: ColoredBox(color: color),
                  ),
                ],
              ),
            ),
          ),
          Text(
            p.state == GoalState.reached
                ? 'Reached with ${p.daysLeft} days to spare'
                : 'Heading for ${goal.metric.format(p.projected)}. '
                      '${p.daysLeft == 0 ? 'Last day.' : 'Needs ${goal.metric.format(p.neededPerDay)} a day for ${p.daysLeft} days.'}',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Explains why editing is not possible for the current role.
class RoleNotice extends StatelessWidget {
  const RoleNotice(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.md),
    child: Row(
      spacing: 8,
      children: [
        Icon(
          Icons.lock_outline_rounded,
          size: 17,
          color: context.colors.onSurfaceVariant,
        ),
        Expanded(child: Text(message, style: context.text.bodySmall)),
      ],
    ),
  );
}

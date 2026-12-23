import 'package:taskflow/core/core.dart';

import '../../domain/planning.dart';

/// Planned minutes against the daily capacity.
class WorkloadMeter extends StatelessWidget {
  const WorkloadMeter({super.key, required this.load, this.color});

  final Workload load;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tone = load.isOverbooked
        ? context.colors.error
        : color ?? context.colors.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${formatMinutes(load.planned)} planned',
                style: context.text.titleSmall,
              ),
            ),
            Text(
              load.isOverbooked
                  ? '${formatMinutes(-load.left)} over'
                  : '${formatMinutes(load.left)} free',
              style: context.text.labelLarge?.copyWith(color: tone),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: load.ratio.clamp(0, 1),
            minHeight: 6,
            color: tone,
            backgroundColor: tone.withValues(alpha: 0.14),
          ),
        ),
        if (load.unestimated > 0) ...[
          const SizedBox(height: 6),
          Text(
            '${load.unestimated} ${load.unestimated == 1 ? 'task has' : 'tasks have'} no estimate',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

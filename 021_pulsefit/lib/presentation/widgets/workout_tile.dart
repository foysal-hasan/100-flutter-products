import 'package:pulsefit/core/core.dart';

import '../../domain/workout.dart';
import '../pages/workout_detail_page.dart';
import '../training_context.dart';

class WorkoutTile extends StatelessWidget {
  const WorkoutTile(this.log, {super.key});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: () => context.push<void>(WorkoutDetailPage(logId: log.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 50,
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: context.colors.outlineVariant),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${log.date.day}',
                  style: context.text.titleMedium?.copyWith(height: 1.1),
                ),
                Text(
                  Fmt.pattern('MMM', log.date),
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                Text(
                  '${Fmt.pattern('EEEE', log.date)} · ${log.minutes} min · '
                  '${log.workingSets.length} sets',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Gap.sm),
          Text(
            log.volume > 0 ? context.unit.volume(log.volume) : 'Bodyweight',
            style: context.text.titleSmall,
          ),
        ],
      ),
    ),
  );
}

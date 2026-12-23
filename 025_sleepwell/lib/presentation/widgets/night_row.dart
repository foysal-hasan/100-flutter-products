import 'package:sleepwell/core/core.dart';

import '../../domain/night.dart';
import '../cubits/sleep_cubits.dart';
import '../pages/night_page.dart';
import 'moon.dart';

class NightRow extends StatelessWidget {
  const NightRow(this.night, {super.key});

  final Night night;

  @override
  Widget build(BuildContext context) {
    final score = night.scoreFor(context.plan.goalHours);
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => context.push<void>(NightPage(id: night.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Moon.score(score, size: 42),
            const SizedBox(width: Gap.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Fmt.weekday(night.wakeTime),
                    style: context.text.titleMedium,
                  ),
                  Text(
                    night.note.isEmpty
                        ? '${Fmt.time(night.bedtime)} to ${Fmt.time(night.wakeTime)}'
                        : night.note,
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  hoursMinutes(night.asleep),
                  style: context.text.titleSmall,
                ),
                Text(
                  'Score $score',
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

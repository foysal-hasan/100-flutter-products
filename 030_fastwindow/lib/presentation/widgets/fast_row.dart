import 'package:fastwindow/core/core.dart';

import '../../domain/fast.dart';
import '../pages/fast_page.dart';
import 'fast_context.dart';

class FastRow extends StatelessWidget {
  const FastRow({super.key, required this.fast});

  final Fast fast;

  @override
  Widget build(BuildContext context) {
    final end = fast.end!;
    final reached = fast.reachedGoal(end);
    final color = reached ? context.colors.tertiary : context.colors.primary;
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(FastPage(fastId: fast.id)),
      child: Row(
        children: [
          ProgressRing(
            value: fast.progress(end),
            size: 50,
            thickness: 6,
            color: color,
            child: Icon(
              reached ? Icons.check_rounded : Icons.timelapse_rounded,
              size: 20,
              color: color,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatHours(fast.elapsed(end)),
                  style: context.text.titleMedium,
                ),
                Text(
                  '${Fmt.weekday(end)}, ${Fmt.time(fast.start)} to ${Fmt.time(end)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                if (fast.note.isNotEmpty)
                  Text(
                    fast.note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium,
                  ),
              ],
            ),
          ),
          if (fast.feeling case final feeling?)
            Icon(feelingIcon(feeling), color: feelingColor(feeling)),
        ],
      ),
    );
  }
}

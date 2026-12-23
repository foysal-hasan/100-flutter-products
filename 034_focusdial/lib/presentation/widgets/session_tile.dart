import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../pages/session_page.dart';
import 'visuals.dart';

class SessionTile extends StatelessWidget {
  const SessionTile({
    super.key,
    required this.session,
    this.showTask = true,
    this.showDay = true,
  });

  final FocusSession session;
  final bool showTask;
  final bool showDay;

  @override
  Widget build(BuildContext context) {
    final task = context.watch<CollectionCubit<FocusTask>>().byId(
      session.taskId ?? '',
    );
    final project = context.projectOf(session.taskId);
    final distractions = session.distractions.length;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => context.push<void>(SessionPage(session: session)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 40,
              decoration: BoxDecoration(
                color: Color(
                  project?.color ?? 0xFF94A3B8,
                ).withValues(alpha: session.completed ? 1 : 0.4),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    showTask
                        ? task?.title ?? 'Unlinked focus'
                        : Fmt.weekday(session.startedAt),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall?.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (showTask && showDay) Fmt.dayMonth(session.startedAt),
                      Fmt.time(session.startedAt),
                      if (!session.completed) 'ended early',
                      if (distractions > 0)
                        '$distractions ${distractions == 1 ? 'distraction' : 'distractions'}',
                    ].join('  ·  '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Gap.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${session.minutes} min', style: context.text.titleSmall),
                const SizedBox(height: 4),
                RatingDots(session.rating),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Five dots; nothing when the session was not rated.
class RatingDots extends StatelessWidget {
  const RatingDots(this.rating, {super.key});

  final int rating;

  @override
  Widget build(BuildContext context) => rating == 0
      ? const SizedBox(height: 6)
      : Semantics(
          label: 'Rated $rating of 5',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 3,
            children: [
              for (var i = 1; i <= 5; i++)
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i <= rating
                        ? context.colors.primary
                        : context.colors.outlineVariant,
                  ),
                ),
            ],
          ),
        );
}

import 'package:classmate/core/core.dart';

import '../../domain/course.dart';
import '../../domain/study.dart';
import '../pages/focus_page.dart';
import '../planner_context.dart';

class SessionTile extends StatelessWidget {
  const SessionTile({super.key, required this.session, this.course});

  final StudySession session;
  final Course? course;

  @override
  Widget build(BuildContext context) {
    final s = session;
    final tone = context.courseTone(course?.color);
    final missed =
        !s.isDone && s.start.dateOnly.isBefore(DateTime.now().dateOnly);
    return Dismissible(
      key: ValueKey('session_${s.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: context.colors.error,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          Icons.delete_outline_rounded,
          color: context.colors.onError,
        ),
      ),
      onDismissed: (_) => context.removeWithUndo(s, 'Session deleted'),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: AppCard(
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
          child: Row(
            children: [
              Container(
                width: 5,
                height: 38,
                decoration: BoxDecoration(
                  color: tone,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    Text(
                      '${Fmt.weekday(s.start)}, ${Fmt.time(s.start)} · ${durationLabel(s.minutes)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: missed
                            ? context.colors.error
                            : context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (s.isDone)
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Icon(Icons.check_circle_rounded, color: tone),
                )
              else
                IconButton(
                  tooltip: 'Start ${s.title}',
                  onPressed: () => context.push<void>(
                    FocusPage(courseId: s.courseId, title: s.title, planned: s),
                  ),
                  icon: Icon(Icons.play_circle_outline_rounded, color: tone),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

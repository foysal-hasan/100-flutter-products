import 'package:calmspace/core/core.dart';

import '../../domain/practice.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/course_page.dart';
import '../pages/session_page.dart';
import 'mood_style.dart';

/// A past practice that leads back to its session or course.
class SittingTile extends StatelessWidget {
  const SittingTile(this.sitting, {super.key});

  final Sitting sitting;

  void _delete(BuildContext context) {
    final cubit = context.read<CollectionCubit<Sitting>>()..remove(sitting.id);
    context.undoToast('Practice removed', () => cubit.add(sitting));
  }

  @override
  Widget build(BuildContext context) {
    final page = sitting.meditationId != null
        ? SessionPage(sessionId: sitting.meditationId!)
        : sitting.courseId != null
        ? CoursePage(courseId: sitting.courseId!)
        : null;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: page == null ? null : () => context.push<void>(page),
      title: Text(sitting.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('${Fmt.weekday(sitting.date)} · ${sitting.minutes} min'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (sitting.before != null && sitting.after != null) ...[
            Icon(
              levelIcon(sitting.before!),
              color: levelColor(sitting.before!),
              size: 22,
            ),
            const Icon(Icons.arrow_right_alt_rounded, size: 18),
            Icon(
              levelIcon(sitting.after!),
              color: levelColor(sitting.after!),
              size: 22,
            ),
          ],
          IconButton(
            tooltip: 'Remove practice',
            onPressed: () => _delete(context),
            icon: const Icon(Icons.close_rounded, size: 18),
          ),
        ],
      ),
    );
  }
}

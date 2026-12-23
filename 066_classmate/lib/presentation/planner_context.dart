import 'package:classmate/core/core.dart';

import '../domain/assignment.dart';
import '../domain/attendance.dart';
import '../domain/course.dart';
import '../domain/exam.dart';
import '../domain/gradebook.dart';
import '../domain/inbox.dart';
import '../domain/planner.dart';
import '../domain/planner_settings.dart';
import '../domain/study.dart';
import '../domain/term.dart';
import 'cubits/settings_cubit.dart';

extension PlannerContext on BuildContext {
  /// Rebuilds the caller when any planner collection changes.
  Planner watchPlanner() => _planner(<T extends Entity>() {
    return watch<CollectionCubit<T>>().items;
  });

  Planner readPlanner() => _planner(<T extends Entity>() {
    return read<CollectionCubit<T>>().items;
  });

  Planner _planner(List<T> Function<T extends Entity>() of) => Planner(
    now: DateTime.now(),
    allCourses: of<Course>(),
    assignments: of<Assignment>(),
    grades: of<GradeItem>(),
    attendance: of<AttendanceMark>(),
    exams: of<Exam>(),
    sessions: of<StudySession>(),
    terms: of<Term>(),
    breaks: of<SchoolBreak>(),
  );

  /// Course colour adjusted so text and icons stay readable in dark mode.
  Color courseTone(int? color) {
    final base = Color(color ?? 0xFF64748B);
    if (Theme.of(this).brightness == Brightness.light) return base;
    final hsl = HSLColor.fromColor(base);
    return hsl.withLightness(hsl.lightness.clamp(0.68, 1.0)).toColor();
  }

  PlannerSettings get settings => watch<PlannerSettingsCubit>().state;

  int get unreadNotices {
    final seen = watch<ReadNoticesCubit>().state;
    return buildNotices(
      watchPlanner(),
      settings,
    ).where((n) => !seen.contains(n.id)).length;
  }

  /// Removes [item] and offers to restore it. Safe to call before a pop.
  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = read<CollectionCubit<T>>()..remove(item.id);
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.add(item),
          ),
        ),
      );
  }

  /// Completes or reopens [task]; completing a repeating task schedules the
  /// next one.
  void toggleTask(Assignment task) {
    final cubit = read<CollectionCubit<Assignment>>();
    final isDone = !task.isDone;
    final next = isDone ? nextOccurrence(task, DateTime.now(), newId()) : null;
    cubit.update(
      task.copyWith(isDone: isDone, repeatWeeks: next == null ? null : 0),
    );
    if (next != null) {
      cubit.add(next);
      toast('Done. Next one is due ${Fmt.weekday(next.due)}');
    }
  }
}

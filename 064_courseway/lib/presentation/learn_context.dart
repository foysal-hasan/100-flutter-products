import 'package:courseway/core/core.dart';

import '../domain/community.dart';
import '../domain/course.dart';
import '../domain/enrolment.dart';
import '../domain/notice.dart';
import '../domain/profile.dart';
import '../domain/study_log.dart';
import '../domain/study_plan.dart';
import 'cubits/prefs_cubit.dart';
import 'cubits/profile_cubit.dart';

/// Derived learning data. `watch` members rebuild the caller; call them in
/// build.
extension LearnContext on BuildContext {
  List<T> watchAll<T extends Entity>() =>
      watch<CollectionCubit<T>>().state.items;

  List<T> readAll<T extends Entity>() => read<CollectionCubit<T>>().items;

  LearnerProfile get watchProfile => watch<ProfileCubit>().profile;

  String get userName => read<AccountCubit>().state.user?.name ?? 'You';

  Course? course(String id) => read<CollectionCubit<Course>>().byId(id);

  Teacher? teacherOf(Course course) =>
      read<CollectionCubit<Teacher>>().byId(course.teacherId);

  Enrolment? watchEnrolment(String courseId) =>
      watch<CollectionCubit<Enrolment>>().byId(courseId);

  /// Enrolled courses with their progress.
  List<(Course, Enrolment)> get watchLearning {
    final courses = {for (final c in watchAll<Course>()) c.id: c};
    return [
      for (final e in watchAll<Enrolment>())
        if (courses[e.id] case final course?) (course, e),
    ];
  }

  Map<String, double> get watchRatings {
    final byCourse = <String, List<Review>>{};
    for (final review in watchAll<Review>()) {
      byCourse.putIfAbsent(review.courseId, () => []).add(review);
    }
    return byCourse.map((id, list) => MapEntry(id, averageRating(list) ?? 0));
  }

  StudyStats get watchStats => StudyStats(watchAll<StudyEntry>());

  StudyPlan get watchPlan {
    final now = DateTime.now();
    return StudyPlan(
      courses: watchLearning,
      rhythm: watch<PrefsCubit>().state.rhythm,
      now: now,
      minutesToday: watchStats.minutesOn(now),
    );
  }

  List<Notice> get watchNotices => noticesFor(
    now: DateTime.now(),
    userName: watch<AccountCubit>().state.user?.name ?? 'You',
    courses: watchAll<Course>(),
    enrolments: watchAll<Enrolment>(),
    threads: watchAll<Thread>(),
    teacherNames: {for (final t in watchAll<Teacher>()) t.id: t.name},
    following: watchProfile.following,
    today: watchPlan.today,
  );
}

/// Changes to an enrolment.
extension LearnActions on BuildContext {
  CollectionCubit<Enrolment> get _enrolments =>
      read<CollectionCubit<Enrolment>>();

  void toggleSaved(String courseId) =>
      read<ProfileCubit>().change((p) => p.toggleSaved(courseId));

  Future<void> enrol(Course course) =>
      _enrolments.add(Enrolment(id: course.id, enrolledAt: DateTime.now()));

  Future<void> changeEnrolment(
    String courseId,
    Enrolment Function(Enrolment enrolment) change,
  ) async {
    final current = _enrolments.byId(courseId);
    if (current == null) return;
    final next = change(current);
    if (next != current) await _enrolments.update(next);
  }

  /// Marks the lesson as done and logs its study time once.
  void finishLesson(Course course, Lesson lesson) {
    final current = _enrolments.byId(course.id);
    if (current == null || current.completed.containsKey(lesson.id)) return;
    final now = DateTime.now();
    _enrolments.update(current.completeLesson(lesson.id, now));
    read<CollectionCubit<StudyEntry>>().add(
      StudyEntry(
        id: newId(),
        courseId: course.id,
        lessonId: lesson.id,
        at: now,
        minutes: lesson.minutes,
      ),
    );
  }

  /// Makes [courseId] the focus course, or clears the focus.
  Future<void> setFocus(String courseId, {required bool isFocus}) async {
    for (final enrolment in _enrolments.items.toList()) {
      final wanted = isFocus && enrolment.id == courseId;
      if (enrolment.isFocus != wanted) {
        await _enrolments.update(enrolment.focus(isFocus: wanted));
      }
    }
  }
}

/// Snack bar with an undo action.
void showUndo(BuildContext context, String message, VoidCallback onUndo) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: false,
          action: SnackBarAction(label: 'Undo', onPressed: onUndo),
        ),
      );

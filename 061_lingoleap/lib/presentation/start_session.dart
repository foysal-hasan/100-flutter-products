import 'package:lingoleap/core/core.dart';

import '../domain/lesson.dart';
import '../domain/planner.dart';
import '../domain/session.dart';
import 'cubits/learner_cubit.dart';
import 'cubits/prefs_cubit.dart';
import 'pages/session_page.dart';
import 'pages/shop_page.dart';
import 'study_context.dart';

/// Entry points into a session, with the checks each one needs.
extension StartSession on BuildContext {
  void startLesson(Lesson lesson) {
    final hearts = read<LearnerCubit>().learner?.heartsAt(DateTime.now()) ?? 0;
    if (hearts == 0) {
      toast('No hearts left. Refill them or practise words to earn one.');
      push<void>(const ShopPage());
      return;
    }
    _open(readPlanner().lesson(lesson));
  }

  void startPractice(PracticeFocus focus) => _open(
    readPlanner().practice(
      focus,
      DateTime.now(),
      size: read<PrefsCubit>().state.reviewSize,
    ),
  );

  void startWordPractice(String title, List<String> wordIds) {
    final planner = readPlanner();
    _open(
      planner.practiceWords(
        title,
        planner.words.where((w) => wordIds.contains(w.id)).toList(),
      ),
    );
  }

  Future<void> startCheckpoint(CourseUnit unit) async {
    final lessons = readAll<Lesson>()
        .where((l) => l.unitId == unit.id)
        .toList();
    final plan = readPlanner().checkpoint(unit, lessons);
    final go = await confirm(
      title: 'Unit ${unit.number} checkpoint',
      message:
          '${plan.exercises.length} questions without hints. Pass with at '
          'most $checkpointMistakes mistakes to complete the whole unit. '
          'It costs no hearts.',
      action: 'Start',
    );
    if (go && mounted) _open(plan);
  }

  void _open(SessionPlan plan) {
    if (plan.exercises.isEmpty) {
      toast('Nothing to practise here yet.');
      return;
    }
    push<void>(SessionPage(plan: plan));
  }
}

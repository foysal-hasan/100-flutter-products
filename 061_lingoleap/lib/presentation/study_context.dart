import 'package:lingoleap/core/core.dart';

import '../domain/learner.dart';
import '../domain/league.dart';
import '../domain/lesson.dart';
import '../domain/notice.dart';
import '../domain/planner.dart';
import '../domain/rewards.dart';
import '../domain/session.dart';
import '../domain/word.dart';
import 'cubits/learner_cubit.dart';
import 'cubits/prefs_cubit.dart';

/// Derived study data. `watch` members rebuild the caller; call them in build.
extension StudyContext on BuildContext {
  List<T> watchAll<T extends Entity>() =>
      watch<CollectionCubit<T>>().state.items;

  List<T> readAll<T extends Entity>() => read<CollectionCubit<T>>().items;

  Learner? get watchLearner => watch<LearnerCubit>().state.items.firstOrNull;

  CoursePath get watchPath => CoursePath(
    lessons: watchAll<Lesson>(),
    completed: watchLearner?.completed ?? const {},
  );

  List<Quest> get watchQuests {
    final learner = watchLearner;
    return learner == null
        ? const []
        : questsFor(DateTime.now(), learner, watchAll<SessionRecord>());
  }

  List<MedalProgress> get watchMedals {
    final learner = watchLearner;
    return learner == null
        ? const []
        : medalProgress(
            learner: learner,
            log: watchAll<SessionRecord>(),
            memories: watchAll<WordMemory>(),
          );
  }

  List<Standing> get watchLeague {
    final now = DateTime.now();
    return standings(
      rivals: watchAll<Rival>(),
      myName: watch<AccountCubit>().state.user?.name ?? 'You',
      myXp: watchLearner?.weekXp(now) ?? 0,
      now: now,
    );
  }

  List<Notice> get watchNotices {
    final learner = watchLearner;
    return learner == null
        ? const []
        : noticesFor(
            now: DateTime.now(),
            learner: learner,
            memories: watchAll<WordMemory>(),
            quests: watchQuests,
            medals: watchMedals,
            table: watchLeague,
          );
  }

  int get watchUnreadNotices {
    final read = watchLearner?.readNotices ?? const {};
    return watchNotices.where((n) => !read.contains(n.id)).length;
  }

  /// Today's quest with [rewardId], without listening.
  Quest? readQuest(String rewardId) {
    final learner = read<LearnerCubit>().learner;
    if (learner == null) return null;
    return questsFor(
      DateTime.now(),
      learner,
      readAll<SessionRecord>(),
    ).where((q) => q.rewardId == rewardId).firstOrNull;
  }

  /// Planner over the latest data; varies with every session taken.
  StudyPlanner readPlanner() => StudyPlanner(
    words: readAll<Word>(),
    memories: readAll<WordMemory>(),
    log: readAll<SessionRecord>(),
    includeTyping: read<PrefsCubit>().state.typing,
    seed: readAll<SessionRecord>().length,
  );
}

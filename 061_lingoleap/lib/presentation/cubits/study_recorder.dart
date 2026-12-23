import 'package:lingoleap/core/core.dart';

import '../../domain/lesson.dart';
import '../../domain/session.dart';
import '../../domain/word.dart';
import 'learner_cubit.dart';
import 'session_cubit.dart';

/// Outcome of a session, shown on the summary page.
class SessionOutcome extends Equatable {
  const SessionOutcome({
    required this.record,
    this.gems = 0,
    this.heartEarned = false,
    this.wasBoosted = false,
    this.practised = const {},
  });

  final SessionRecord record;
  final int gems;
  final bool heartEarned;
  final bool wasBoosted;

  /// Word id to whether it was remembered.
  final Map<String, bool> practised;

  @override
  List<Object?> get props => [record, gems, heartEarned, wasBoosted, practised];
}

/// Writes the results of a finished session to every affected collection.
class StudyRecorder {
  const StudyRecorder({
    required this.learner,
    required this.memories,
    required this.sessions,
    required this.lessons,
  });

  factory StudyRecorder.of(BuildContext context) => StudyRecorder(
    learner: context.read<LearnerCubit>(),
    memories: context.read<CollectionCubit<WordMemory>>(),
    sessions: context.read<CollectionCubit<SessionRecord>>(),
    lessons: context.read<CollectionCubit<Lesson>>(),
  );

  static const newLessonGems = 5;
  static const checkpointGems = 15;

  final LearnerCubit learner;
  final CollectionCubit<WordMemory> memories;
  final CollectionCubit<SessionRecord> sessions;
  final CollectionCubit<Lesson> lessons;

  SessionOutcome finish(
    SessionPlan plan,
    SessionState state,
    DateTime startedAt,
  ) => _record(
    plan: plan,
    correct: state.total - state.missed,
    mistakes: state.mistakes,
    practised: state.firstTry,
    startedAt: startedAt,
  );

  SessionOutcome finishStory({
    required SessionPlan plan,
    required int correct,
    required int total,
    required DateTime startedAt,
  }) => _record(
    plan: plan,
    correct: correct,
    total: total,
    mistakes: const [],
    practised: const {},
    startedAt: startedAt,
  );

  SessionOutcome _record({
    required SessionPlan plan,
    required int correct,
    required List<Mistake> mistakes,
    required Map<String, bool> practised,
    required DateTime startedAt,
    int? total,
  }) {
    final now = DateTime.now();
    final current = learner.learner!;
    final unlocked = switch (plan.kind) {
      SessionKind.lesson => {plan.refId},
      SessionKind.checkpoint => {
        for (final lesson in lessons.items)
          if (lesson.unitId == plan.refId) lesson.id,
      },
      _ => const <String>{},
    };
    final isNew =
        !current.completed.containsAll(unlocked) ||
        (plan.kind == SessionKind.story &&
            !current.stories.contains(plan.refId));
    final boosted = current.boosts > 0;
    final xp = sessionXp(
      kind: plan.kind,
      correct: correct,
      mistakes: mistakes.length,
      repeated: !isNew,
      boosted: boosted,
    );
    final gems = !isNew
        ? 0
        : plan.kind == SessionKind.checkpoint
        ? checkpointGems
        : newLessonGems;
    final earnsHeart =
        plan.kind == SessionKind.practice && current.heartsAt(now) < 5;
    learner.change((l) {
      final updated = l
          .earn(xp, now)
          .copyWith(
            gems: l.gems + gems,
            boosts: boosted ? l.boosts - 1 : l.boosts,
            completed: {...l.completed, ...unlocked},
            stories: {
              ...l.stories,
              if (plan.kind == SessionKind.story) plan.refId,
            },
          );
      return earnsHeart ? updated.gainHeart(now) : updated;
    });
    final record = SessionRecord(
      id: newId(),
      kind: plan.kind,
      refId: plan.refId,
      title: plan.title,
      at: now,
      xp: xp,
      correct: correct,
      total: total ?? plan.exercises.length,
      seconds: now.difference(startedAt).inSeconds.clamp(1, 3600),
      mistakes: mistakes,
    );
    sessions.add(record);
    _remember(practised, now);
    return SessionOutcome(
      record: record,
      gems: gems,
      heartEarned: earnsHeart,
      wasBoosted: boosted,
      practised: practised,
    );
  }

  Future<void> _remember(Map<String, bool> practised, DateTime now) async {
    for (final MapEntry(key: id, value: correct) in practised.entries) {
      await saveMemory(
        memories,
        id,
        (m) => m.review(wasCorrect: correct, now: now),
      );
    }
  }
}

/// Creates or updates the memory of word [id].
Future<void> saveMemory(
  CollectionCubit<WordMemory> memories,
  String id,
  WordMemory Function(WordMemory memory) change,
) async {
  final current = memories.byId(id);
  final next = change(current ?? WordMemory(id: id, dueAt: DateTime.now()));
  await (current == null ? memories.add(next) : memories.update(next));
}

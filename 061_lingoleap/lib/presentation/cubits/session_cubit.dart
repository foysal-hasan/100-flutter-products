import 'package:lingoleap/core/core.dart';

import '../../domain/answer_check.dart';
import '../../domain/exercise.dart';
import '../../domain/session.dart';

class SessionState extends Equatable {
  const SessionState({
    required this.queue,
    required this.total,
    this.step = 0,
    this.picked = const [],
    this.typed = '',
    this.grade,
    this.mistakes = const [],
    this.firstTry = const {},
    this.missed = 0,
  });

  /// Exercises still to be answered; the first is on screen.
  final List<Exercise> queue;
  final int total;

  /// Increases with every exercise shown, including repeats.
  final int step;

  /// Indexes of the selected options, in tap order.
  final List<int> picked;
  final String typed;

  /// Null until the answer is checked.
  final Grade? grade;
  final List<Mistake> mistakes;

  /// First answer per word: right or wrong.
  final Map<String, bool> firstTry;

  /// Exercises missed at least once.
  final int missed;

  bool get isFinished => queue.isEmpty;
  bool get isChecked => grade != null;
  double get progress => total == 0 ? 0 : (total - queue.length) / total;

  bool get canCheck =>
      !isFinished &&
      (queue.first.kind == ExerciseKind.typed
          ? typed.trim().isNotEmpty
          : picked.isNotEmpty);

  @override
  List<Object?> get props => [
    queue,
    total,
    step,
    picked,
    typed,
    grade,
    mistakes,
    firstTry,
    missed,
  ];
}

/// Runs one session. In lessons and practice a missed exercise returns at the
/// end of the queue; a checkpoint asks everything once.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this.plan, {this.strictAccents = false})
    : super(SessionState(queue: plan.exercises, total: plan.exercises.length));

  final SessionPlan plan;
  final bool strictAccents;
  final DateTime startedAt = DateTime.now();

  bool get repeatsMistakes => plan.kind != SessionKind.checkpoint;

  /// A checkpoint ends early once too many answers are wrong.
  bool get hasFailed =>
      plan.kind == SessionKind.checkpoint &&
      state.mistakes.length > checkpointMistakes;

  void toggle(int option) {
    if (state.isChecked) return;
    final picked = state.queue.first.kind == ExerciseKind.wordBank
        ? state.picked.contains(option)
              ? state.picked.where((o) => o != option).toList()
              : [...state.picked, option]
        : [option];
    _emit(picked: picked);
  }

  void type(String value) {
    if (!state.isChecked) _emit(typed: value);
  }

  /// Grades the current answer.
  Grade check() {
    final exercise = state.queue.first;
    final response = exercise.kind == ExerciseKind.typed
        ? state.typed
        : state.picked.map((i) => exercise.options[i]).join(' ');
    final grade = exercise.grade(response, strictAccents: strictAccents);
    _settle(exercise, grade, response);
    return grade;
  }

  /// Completes a matching exercise. Mismatched pairs are only noted.
  void completeMatch(Set<String> confusedWordIds) {
    final exercise = state.queue.first;
    _emit(
      grade: Grade.exact,
      firstTry: {
        for (final id in exercise.wordIds) id: !confusedWordIds.contains(id),
        ...state.firstTry,
      },
    );
  }

  void next() {
    final [current, ...rest] = state.queue;
    final repeats = repeatsMistakes && state.grade == Grade.wrong;
    emit(
      SessionState(
        queue: [...rest, if (repeats) current],
        total: state.total,
        step: state.step + 1,
        mistakes: state.mistakes,
        firstTry: state.firstTry,
        missed: state.missed,
      ),
    );
  }

  void _settle(Exercise exercise, Grade grade, String response) {
    final isFirstMiss =
        !grade.isCorrect &&
        !state.mistakes.any((m) => m.prompt == exercise.prompt);
    _emit(
      picked: state.picked,
      typed: state.typed,
      grade: grade,
      missed: state.missed + (isFirstMiss ? 1 : 0),
      mistakes: [
        ...state.mistakes,
        if (!grade.isCorrect)
          Mistake(
            prompt: exercise.prompt,
            response: response,
            answer: exercise.answer,
            wordId: exercise.wordIds.first,
          ),
      ],
      // A later miss overrides an earlier success for the same word.
      firstTry: {
        ...state.firstTry,
        for (final id in exercise.wordIds)
          id: grade.isCorrect && (state.firstTry[id] ?? true),
      },
    );
  }

  void _emit({
    List<int> picked = const [],
    String typed = '',
    Grade? grade,
    List<Mistake>? mistakes,
    Map<String, bool>? firstTry,
    int? missed,
  }) => emit(
    SessionState(
      queue: state.queue,
      total: state.total,
      step: state.step,
      picked: picked,
      typed: typed,
      grade: grade,
      mistakes: mistakes ?? state.mistakes,
      firstTry: firstTry ?? state.firstTry,
      missed: missed ?? state.missed,
    ),
  );
}

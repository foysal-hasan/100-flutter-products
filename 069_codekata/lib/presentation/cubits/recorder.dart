import 'package:codekata/core/core.dart';

import '../../domain/challenge.dart';
import '../../domain/kata.dart';
import '../../domain/progress.dart';
import '../../domain/runtime/runner.dart';

/// Writes everything the learner does: answers, attempts, points and days.
class Recorder {
  const Recorder(this._attempts, this._recalls, this._days);

  factory Recorder.of(BuildContext context) =>
      Recorder(context.read(), context.read(), context.read());

  final CollectionCubit<Attempt> _attempts;
  final CollectionCubit<Recall> _recalls;
  final CollectionCubit<PracticeDay> _days;

  static const pointsPerAnswer = 2;

  Recall _recall(String kataId) =>
      _recalls.byId(kataId) ?? Recall(id: kataId, due: DateTime.now());

  void answer(Kata kata, {required bool correctly}) {
    _put(
      _recalls,
      _recall(kata.id).answered(correctly: correctly, now: DateTime.now()),
    );
    _logDay(
      answers: 1,
      correct: correctly ? 1 : 0,
      points: correctly ? pointsPerAnswer : 0,
    );
  }

  void toggleStar(String kataId) {
    final recall = _recall(kataId);
    _put(_recalls, recall.copyWith(isStarred: !recall.isStarred));
  }

  void setNote(String kataId, String note) =>
      _put(_recalls, _recall(kataId).copyWith(note: note.trim()));

  Attempt _attempt(Challenge challenge) =>
      _attempts.byId(challenge.id) ??
      Attempt(
        id: challenge.id,
        code: challenge.starter,
        updatedAt: DateTime.now(),
      );

  /// Keeps [code] without counting a run.
  void saveDraft(Challenge challenge, String code) {
    final attempt = _attempt(challenge);
    if (attempt.code == code) return;
    _put(_attempts, attempt.copyWith(code: code, updatedAt: DateTime.now()));
  }

  void takeHint(Challenge challenge) {
    final attempt = _attempt(challenge);
    if (attempt.hintsUsed >= challenge.hints.length) return;
    // Hints read after solving are free.
    if (attempt.isSolved) return;
    _put(_attempts, attempt.copyWith(hintsUsed: attempt.hintsUsed + 1));
  }

  void revealSolution(Challenge challenge) {
    final attempt = _attempt(challenge);
    if (!attempt.isSolved) {
      _put(_attempts, attempt.copyWith(sawSolution: true));
    }
  }

  /// Stores a test run and returns the points earned by it.
  int recordRun(Challenge challenge, String code, TestReport report) {
    final before = _attempt(challenge);
    final now = DateTime.now();
    final after = before.copyWith(
      code: code,
      updatedAt: now,
      runs: before.runs + 1,
      solvedAt: before.solvedAt ?? (report.isSolved ? now : null),
    );
    _put(_attempts, after);
    if (before.isSolved || !after.isSolved) return 0;
    final points = pointsFor(challenge, after);
    _logDay(points: points);
    return points;
  }

  void _logDay({int answers = 0, int correct = 0, int points = 0}) {
    final id = PracticeDay.idOf(DateTime.now());
    _put(
      _days,
      (_days.byId(id) ?? PracticeDay(id: id)).plus(
        answers: answers,
        correct: correct,
        points: points,
      ),
    );
  }

  static void _put<T extends Entity>(CollectionCubit<T> cubit, T item) =>
      cubit.byId(item.id) == null ? cubit.add(item) : cubit.update(item);
}

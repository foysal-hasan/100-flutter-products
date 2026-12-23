import 'package:wordsmith/core/core.dart';

import '../../domain/progress.dart';
import '../../domain/review.dart';

/// Writes practice answers to the review schedule and the daily log.
class StudyRecorder {
  const StudyRecorder(this._reviews, this._days);

  factory StudyRecorder.of(BuildContext context) =>
      StudyRecorder(context.read(), context.read());

  final CollectionCubit<Review> _reviews;
  final CollectionCubit<StudyDay> _days;

  Review? reviewOf(String wordId) => _reviews.byId(wordId);

  void rate(String wordId, Rating rating) {
    _putReview(schedule(_reviews.byId(wordId), wordId, rating, DateTime.now()));
    _log(correctly: rating != Rating.again);
  }

  /// Takes back a [rate] call. [before] is the review it replaced.
  void undo(String wordId, Rating rating, Review? before) {
    before == null ? _reviews.remove(wordId) : _reviews.update(before);
    final day = _days.byId(StudyDay.idOf(DateTime.now()));
    if (day == null || day.answers == 0) return;
    _days.update(
      StudyDay(
        id: day.id,
        answers: day.answers - 1,
        correct: day.correct - (rating == Rating.again ? 0 : 1),
      ),
    );
  }

  /// A quiz answer. Misses bring the word back today; hits only count as a
  /// review when the word was due.
  void quizAnswer(String wordId, {required bool correctly}) {
    final now = DateTime.now();
    final review = _reviews.byId(wordId);
    if (!correctly) {
      _putReview(schedule(review, wordId, Rating.again, now));
    } else if (review == null || review.isDue(now)) {
      _putReview(schedule(review, wordId, Rating.good, now));
    }
    _log(correctly: correctly);
  }

  void _putReview(Review next) => _reviews.byId(next.id) == null
      ? _reviews.add(next)
      : _reviews.update(next);

  void _log({required bool correctly}) {
    final id = StudyDay.idOf(DateTime.now());
    final day = _days.byId(id);
    day == null
        ? _days.add(StudyDay(id: id).plus(correctly: correctly))
        : _days.update(day.plus(correctly: correctly));
  }
}

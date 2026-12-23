import 'package:wordsmith/core/core.dart';

import '../../domain/review.dart';
import '../../domain/word.dart';
import 'study_recorder.dart';

class ReviewState extends Equatable {
  const ReviewState({
    required this.queue,
    this.isRevealed = false,
    this.done = const [],
  });

  /// Cards still to answer; the first one is showing.
  final List<Word> queue;
  final bool isRevealed;
  final List<({Word word, Rating rating, Review? before})> done;

  bool get isFinished => queue.isEmpty;
  double get progress =>
      queue.isEmpty ? 1 : done.length / (done.length + queue.length);

  @override
  List<Object?> get props => [queue, isRevealed, done];
}

/// Flashcard session. Forgotten words return at the end of the queue.
class ReviewCubit extends Cubit<ReviewState> {
  ReviewCubit(List<Word> words, this._recorder)
    : super(ReviewState(queue: words));

  final StudyRecorder _recorder;

  Review? get current => _recorder.reviewOf(state.queue.first.id);

  void reveal() =>
      emit(ReviewState(queue: state.queue, isRevealed: true, done: state.done));

  void rate(Rating rating) {
    if (!state.isRevealed || state.isFinished) return;
    final word = state.queue.first;
    final before = current;
    _recorder.rate(word.id, rating);
    emit(
      ReviewState(
        queue: [...state.queue.skip(1), if (rating == Rating.again) word],
        done: [...state.done, (word: word, rating: rating, before: before)],
      ),
    );
  }

  void undo() {
    if (state.done.isEmpty) return;
    final last = state.done.last;
    _recorder.undo(last.word.id, last.rating, last.before);
    final queue = [...state.queue];
    if (last.rating == Rating.again) queue.removeLast();
    emit(
      ReviewState(
        queue: [last.word, ...queue],
        isRevealed: true,
        done: state.done.sublist(0, state.done.length - 1),
      ),
    );
  }
}

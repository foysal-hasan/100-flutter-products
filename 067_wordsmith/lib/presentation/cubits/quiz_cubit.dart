import 'package:wordsmith/core/core.dart';

import '../../domain/quiz.dart';
import '../../domain/word.dart';
import 'study_recorder.dart';

class QuizState extends Equatable {
  const QuizState({
    this.index = 0,
    this.answer,
    this.wasCorrect,
    this.missed = const [],
  });

  final int index;

  /// Chosen word id or typed text; null until answered.
  final String? answer;
  final bool? wasCorrect;
  final List<Word> missed;

  @override
  List<Object?> get props => [index, answer, wasCorrect, missed];
}

class QuizCubit extends Cubit<QuizState> {
  QuizCubit({
    required this.questions,
    required this.mode,
    required this.source,
    required StudyRecorder recorder,
    required CollectionCubit<QuizResult> results,
    this.forgiveTypos = true,
  }) : _recorder = recorder,
       _results = results,
       super(const QuizState());

  final List<QuizQuestion> questions;
  final QuizMode mode;
  final String source;
  final bool forgiveTypos;
  final StudyRecorder _recorder;
  final CollectionCubit<QuizResult> _results;

  bool get isFinished => state.index >= questions.length;
  int get score => questions.length - state.missed.length;

  void choose(Word choice) =>
      _record(choice.id, choice.id == questions[state.index].word.id);

  void type(String text) {
    final result = checkSpelling(text, questions[state.index].word.term);
    _record(
      text.trim(),
      result == Spelling.exact || (forgiveTypos && result == Spelling.close),
    );
  }

  void _record(String answer, bool correctly) {
    if (isFinished || state.answer != null) return;
    final word = questions[state.index].word;
    _recorder.quizAnswer(word.id, correctly: correctly);
    emit(
      QuizState(
        index: state.index,
        answer: answer,
        wasCorrect: correctly,
        missed: correctly ? state.missed : [...state.missed, word],
      ),
    );
  }

  void next() {
    if (state.answer == null) return;
    emit(QuizState(index: state.index + 1, missed: state.missed));
    if (isFinished) {
      _results.add(
        QuizResult(
          id: newId(),
          at: DateTime.now(),
          mode: mode,
          source: source,
          total: questions.length,
          missedIds: [for (final w in state.missed) w.id],
        ),
      );
    }
  }
}

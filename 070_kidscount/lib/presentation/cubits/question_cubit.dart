import 'dart:async';

import 'package:kidscount/core/core.dart';

import '../../domain/question.dart';

class QuestionState extends Equatable {
  const QuestionState({
    this.index = 0,
    this.wrong = const {},
    this.isSolved = false,
    this.results = const [],
  });

  final int index;

  /// Answers tried and ruled out.
  final Set<int> wrong;
  final bool isSolved;

  /// Whether each finished task was right at the first try.
  final List<bool> results;

  @override
  List<Object?> get props => [index, wrong, isSolved, results];
}

/// Leads through [questions]. Wrong answers are ruled out instead of ending
/// the task, so every task ends with a success.
class QuestionCubit extends Cubit<QuestionState> {
  QuestionCubit(
    this.questions, {
    required this.showAnswerAfter,
    required this.onFinished,
    this.pause = const Duration(milliseconds: 1100),
  }) : super(const QuestionState());

  final List<Question> questions;
  final int showAnswerAfter;
  final void Function(int correct, List<String> mistakes) onFinished;

  /// Time to enjoy the right answer.
  final Duration pause;
  final _mistakes = <String>[];
  Timer? _advance;

  Question get current => questions[state.index];
  bool get showsAnswer => state.wrong.length >= showAnswerAfter;

  /// Returns whether [option] is right, or null when it cannot be chosen.
  bool? choose(int option) {
    if (state.isSolved || state.wrong.contains(option)) return null;
    if (option != current.answer) {
      emit(
        QuestionState(
          index: state.index,
          wrong: {...state.wrong, option},
          results: state.results,
        ),
      );
      return false;
    }
    if (state.wrong.isNotEmpty) _mistakes.add(current.summary);
    emit(
      QuestionState(
        index: state.index,
        wrong: state.wrong,
        isSolved: true,
        results: [...state.results, state.wrong.isEmpty],
      ),
    );
    _advance = Timer(pause, _next);
    return true;
  }

  void _next() {
    if (isClosed) return;
    if (state.index + 1 == questions.length) {
      onFinished(state.results.where((r) => r).length, _mistakes);
    } else {
      emit(QuestionState(index: state.index + 1, results: state.results));
    }
  }

  @override
  Future<void> close() {
    _advance?.cancel();
    return super.close();
  }
}

import 'dart:math';

import 'package:codekata/core/core.dart';

import '../../domain/kata.dart';
import 'recorder.dart';

class QuizState extends Equatable {
  const QuizState({
    required this.options,
    this.index = 0,
    this.choice,
    this.missed = const [],
  });

  final int index;

  /// Options of the current question in display order.
  final List<String> options;
  final String? choice;
  final List<Kata> missed;

  @override
  List<Object?> get props => [index, options, choice, missed];
}

class QuizCubit extends Cubit<QuizState> {
  QuizCubit(this.katas, this._recorder, {Random? random})
    : _random = random ?? Random(),
      super(const QuizState(options: [])) {
    emit(QuizState(options: katas.first.shuffled(_random)));
  }

  final List<Kata> katas;
  final Recorder _recorder;
  final Random _random;

  bool get isFinished => state.index >= katas.length;
  int get score => katas.length - state.missed.length;

  void choose(String option) {
    if (isFinished || state.choice != null) return;
    final kata = katas[state.index];
    final correctly = option == kata.answer;
    _recorder.answer(kata, correctly: correctly);
    emit(
      QuizState(
        index: state.index,
        options: state.options,
        choice: option,
        missed: correctly ? state.missed : [...state.missed, kata],
      ),
    );
  }

  void next() {
    final index = state.index + 1;
    emit(
      QuizState(
        index: index,
        options: index < katas.length
            ? katas[index].shuffled(_random)
            : const [],
        missed: state.missed,
      ),
    );
  }
}

import 'dart:async';
import 'dart:math';

import 'package:codekata/core/core.dart';

import '../../domain/kata.dart';
import '../../domain/progress.dart';
import 'recorder.dart';

class SprintState extends Equatable {
  const SprintState({
    required this.kata,
    required this.options,
    required this.secondsLeft,
    this.choice,
    this.correct = 0,
    this.total = 0,
    this.isFinished = false,
  });

  final Kata kata;
  final List<String> options;
  final int secondsLeft;
  final String? choice;
  final int correct;
  final int total;
  final bool isFinished;

  @override
  List<Object?> get props => [
    kata,
    options,
    secondsLeft,
    choice,
    correct,
    total,
    isFinished,
  ];
}

/// As many questions as possible before the time is up.
class SprintCubit extends Cubit<SprintState> {
  SprintCubit._(
    this._pool,
    this.track,
    this._recorder,
    this._results,
    this._random,
    super.initialState,
  ) {
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  factory SprintCubit({
    required List<Kata> katas,
    required String track,
    required int seconds,
    required Recorder recorder,
    required CollectionCubit<SprintResult> results,
    Random? random,
  }) {
    final r = random ?? Random();
    final pool = [...katas]..shuffle(r);
    return SprintCubit._(
      pool,
      track,
      recorder,
      results,
      r,
      SprintState(
        kata: pool.first,
        options: pool.first.shuffled(r),
        secondsLeft: seconds,
      ),
    );
  }

  final List<Kata> _pool;
  final String track;
  final Recorder _recorder;
  final CollectionCubit<SprintResult> _results;
  final Random _random;
  late final Timer _clock;
  Timer? _advance;
  int _position = 0;

  void _tick() {
    if (state.secondsLeft <= 1) {
      _finish();
    } else {
      _emit(secondsLeft: state.secondsLeft - 1, choice: state.choice);
    }
  }

  void choose(String option) {
    if (state.isFinished || state.choice != null) return;
    final correctly = option == state.kata.answer;
    _recorder.answer(state.kata, correctly: correctly);
    _emit(
      choice: option,
      correct: state.correct + (correctly ? 1 : 0),
      total: state.total + 1,
    );
    // A mistake stays visible a little longer.
    _advance = Timer(
      Duration(milliseconds: correctly ? 350 : 1100),
      _nextQuestion,
    );
  }

  void _nextQuestion() {
    if (isClosed || state.isFinished) return;
    _position++;
    if (_position % _pool.length == 0) _pool.shuffle(_random);
    final kata = _pool[_position % _pool.length];
    _emit(kata: kata, options: kata.shuffled(_random));
  }

  void _finish() {
    _clock.cancel();
    _advance?.cancel();
    if (state.total > 0) {
      _results.add(
        SprintResult(
          id: newId(),
          track: track,
          correct: state.correct,
          total: state.total,
          at: DateTime.now(),
        ),
      );
    }
    _emit(secondsLeft: 0, isFinished: true);
  }

  void _emit({
    Kata? kata,
    List<String>? options,
    int? secondsLeft,
    String? choice,
    int? correct,
    int? total,
    bool isFinished = false,
  }) => emit(
    SprintState(
      kata: kata ?? state.kata,
      options: options ?? state.options,
      secondsLeft: secondsLeft ?? state.secondsLeft,
      choice: choice,
      correct: correct ?? state.correct,
      total: total ?? state.total,
      isFinished: isFinished,
    ),
  );

  @override
  Future<void> close() {
    _clock.cancel();
    _advance?.cancel();
    return super.close();
  }
}

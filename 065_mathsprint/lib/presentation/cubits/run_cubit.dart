import 'dart:async';

import 'package:mathsprint/core/core.dart';

import '../../domain/run.dart';
import '../../domain/skill.dart';

const practiceCount = 10;
const marathonCount = 20;

/// What to run. Without [count] the run ends by time or by a mistake.
class RunConfig {
  const RunConfig({
    required this.kind,
    required this.title,
    required this.level,
    required this.next,
    this.skill,
    this.limitSeconds = 0,
    this.count = 0,
    this.rival,
  });

  final RunKind kind;
  final String title;
  final Skill? skill;
  final int level;
  final int limitSeconds;
  final int count;

  /// Problem number [index], counted from zero.
  final Problem Function(int index) next;

  /// Best run so far, shown as an opponent.
  final Run? rival;

  bool get isTimed => limitSeconds > 0;
  bool get repeatsMisses => kind == RunKind.practice;
}

class RunState extends Equatable {
  const RunState({
    required this.problem,
    required this.countdownMs,
    this.input = '',
    this.elapsedMs = 0,
    this.answers = const [],
    this.open = const [],
    this.isShowingMiss = false,
    this.isFinished = false,
  });

  final Problem problem;

  /// Time until the start; the clock runs once it is zero.
  final int countdownMs;
  final String input;
  final int elapsedMs;
  final List<Answer> answers;

  /// Practice only: problems still to solve, the current one included.
  final List<Problem> open;

  /// Practice only: waits on the solution of a missed problem.
  final bool isShowingMiss;
  final bool isFinished;

  bool get isRunning => countdownMs <= 0 && !isFinished;
  Answer? get last => answers.lastOrNull;
  int get correct => answers.where((a) => a.isCorrect).length;

  RunState copyWith({
    Problem? problem,
    int? countdownMs,
    String? input,
    int? elapsedMs,
    List<Answer>? answers,
    List<Problem>? open,
    bool? isShowingMiss,
    bool? isFinished,
  }) => RunState(
    problem: problem ?? this.problem,
    countdownMs: countdownMs ?? this.countdownMs,
    input: input ?? this.input,
    elapsedMs: elapsedMs ?? this.elapsedMs,
    answers: answers ?? this.answers,
    open: open ?? this.open,
    isShowingMiss: isShowingMiss ?? this.isShowingMiss,
    isFinished: isFinished ?? this.isFinished,
  );

  @override
  List<Object?> get props => [
    problem,
    countdownMs,
    input,
    elapsedMs,
    answers,
    open,
    isShowingMiss,
    isFinished,
  ];
}

class RunCubit extends Cubit<RunState> {
  RunCubit(this.config, {required this.autoCheck, int countdownMs = 2100})
    : super(_start(config, countdownMs)) {
    _timer = Timer.periodic(const Duration(milliseconds: _tickMs), (_) {
      _tick();
    });
  }

  static const _tickMs = 100;
  static const _maxDigits = 6;

  final RunConfig config;
  final bool autoCheck;
  late final Timer _timer;
  int _shownAtMs = 0;

  /// Stops the clock while a dialog is open.
  bool isPaused = false;

  static RunState _start(RunConfig config, int countdownMs) {
    final open = config.repeatsMisses
        ? [for (var i = 0; i < config.count; i++) config.next(i)]
        : const <Problem>[];
    return RunState(
      problem: open.firstOrNull ?? config.next(0),
      countdownMs: config.kind == RunKind.practice ? 0 : countdownMs,
      open: open,
    );
  }

  void _tick() {
    if (isPaused || state.isFinished) return;
    if (state.countdownMs > 0) {
      emit(state.copyWith(countdownMs: state.countdownMs - _tickMs));
      return;
    }
    final elapsed = state.elapsedMs + _tickMs;
    final isOver = config.isTimed && elapsed >= config.limitSeconds * 1000;
    emit(state.copyWith(elapsedMs: elapsed, isFinished: isOver));
  }

  void type(String digit) {
    if (!state.isRunning ||
        state.isShowingMiss ||
        state.input.length >= _maxDigits) {
      return;
    }
    final input = state.input == '0' ? digit : state.input + digit;
    emit(state.copyWith(input: input));
    if (autoCheck && input.length >= '${state.problem.answer}'.length) {
      submit();
    }
  }

  void erase() {
    if (state.input.isEmpty) return;
    emit(
      state.copyWith(input: state.input.substring(0, state.input.length - 1)),
    );
  }

  void submit() {
    final given = int.tryParse(state.input);
    if (given == null || !state.isRunning || state.isShowingMiss) return;
    final answer = Answer(
      problem: state.problem,
      given: given,
      ms: state.elapsedMs - _shownAtMs,
    );
    final answers = [...state.answers, answer];
    if (config.repeatsMisses && !answer.isCorrect) {
      emit(state.copyWith(answers: answers, isShowingMiss: true));
      return;
    }
    _advance(answers, missed: !answer.isCorrect);
  }

  /// Leaves the solution of a missed practice problem.
  void acknowledge() {
    if (state.isShowingMiss) _advance(state.answers, missed: true);
  }

  void _advance(List<Answer> answers, {required bool missed}) {
    _shownAtMs = state.elapsedMs;
    final open = config.repeatsMisses
        ? [...state.open.skip(1), if (missed) state.problem]
        : const <Problem>[];
    final isOver =
        (config.repeatsMisses && open.isEmpty) ||
        (!config.repeatsMisses &&
            config.count > 0 &&
            answers.length >= config.count) ||
        (config.kind == RunKind.survival && missed);
    emit(
      RunState(
        problem: isOver
            ? state.problem
            : open.firstOrNull ?? config.next(answers.length),
        countdownMs: 0,
        elapsedMs: state.elapsedMs,
        answers: answers,
        open: open,
        isFinished: isOver,
      ),
    );
  }

  @override
  Future<void> close() {
    _timer.cancel();
    return super.close();
  }
}

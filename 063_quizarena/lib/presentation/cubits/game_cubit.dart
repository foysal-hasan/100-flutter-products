import 'dart:async';
import 'dart:math' as math;

import 'package:quizarena/core/core.dart';

import '../../domain/game_record.dart';
import '../../domain/player.dart';
import '../../domain/question.dart';
import '../../domain/scoring.dart';

const survivalLives = 3;

/// What to play.
class GameConfig extends Equatable {
  const GameConfig({
    required this.mode,
    required this.label,
    required this.questions,
    required this.seconds,
    this.category,
    this.refId = '',
  });

  final GameMode mode;
  final String label;
  final List<Question> questions;
  final int seconds;
  final QuizCategory? category;
  final String refId;

  bool get isSurvival => mode == GameMode.survival;

  int secondsFor(int index) =>
      isSurvival ? survivalSeconds(seconds, index) : seconds;

  @override
  List<Object?> get props => [mode, label, questions, seconds, category, refId];
}

class GameState extends Equatable {
  const GameState({
    required this.secondsLeft,
    this.index = 0,
    this.revealed = false,
    this.selected,
    this.hidden = const {},
    this.used = const {},
    this.answers = const [],
    this.streak = 0,
    this.lives = survivalLives,
  });

  final int index;
  final int secondsLeft;

  /// True once answered or timed out.
  final bool revealed;
  final int? selected;

  /// Options removed by 50:50.
  final Set<int> hidden;
  final Set<Lifeline> used;
  final List<GivenAnswer> answers;
  final int streak;

  /// Only counts in survival.
  final int lives;

  int get points => answers.fold(0, (sum, a) => sum + a.points);

  GameState copyWith({
    int? secondsLeft,
    bool? revealed,
    int? selected,
    Set<int>? hidden,
    Set<Lifeline>? used,
    List<GivenAnswer>? answers,
    int? streak,
    int? lives,
  }) => GameState(
    index: index,
    secondsLeft: secondsLeft ?? this.secondsLeft,
    revealed: revealed ?? this.revealed,
    selected: selected ?? this.selected,
    hidden: hidden ?? this.hidden,
    used: used ?? this.used,
    answers: answers ?? this.answers,
    streak: streak ?? this.streak,
    lives: lives ?? this.lives,
  );

  @override
  List<Object?> get props => [
    index,
    secondsLeft,
    revealed,
    selected,
    hidden,
    used,
    answers,
    streak,
    lives,
  ];
}

class GameCubit extends Cubit<GameState> {
  GameCubit(this.config) : super(GameState(secondsLeft: config.secondsFor(0))) {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  final GameConfig config;
  final DateTime startedAt = DateTime.now();
  late final Timer _timer;

  /// Stops the clock while a dialog is open.
  bool isPaused = false;

  bool get isFinished =>
      state.index >= config.questions.length ||
      (config.isSurvival && state.lives == 0 && !state.revealed);

  Question get question => config.questions[state.index];

  void _tick() {
    if (isPaused || isFinished || state.revealed) return;
    if (state.secondsLeft > 1) {
      emit(state.copyWith(secondsLeft: state.secondsLeft - 1));
    } else {
      _settle(null);
    }
  }

  void answer(int option) {
    if (!state.revealed && !isFinished) _settle(option);
  }

  void _settle(int? option) {
    final isCorrect = option == question.answer;
    final points = isCorrect
        ? answerPoints(
            difficulty: question.difficulty,
            secondsLeft: state.secondsLeft,
            secondsTotal: config.secondsFor(state.index),
            streak: state.streak,
          )
        : 0;
    emit(
      state.copyWith(
        secondsLeft: option == null ? 0 : null,
        selected: option,
        revealed: true,
        streak: isCorrect ? state.streak + 1 : 0,
        lives: isCorrect ? state.lives : state.lives - 1,
        answers: [
          ...state.answers,
          GivenAnswer(
            questionId: question.id,
            picked: option,
            isCorrect: isCorrect,
            points: points,
          ),
        ],
      ),
    );
  }

  /// Each lifeline works once per game. Returns whether it was used.
  bool use(Lifeline lifeline) {
    if (!config.mode.allowsLifelines ||
        state.revealed ||
        state.used.contains(lifeline)) {
      return false;
    }
    final used = {...state.used, lifeline};
    switch (lifeline) {
      case Lifeline.fiftyFifty:
        final wrong = [
          for (var i = 0; i < question.options.length; i++)
            if (i != question.answer) i,
        ]..shuffle(math.Random());
        emit(state.copyWith(used: used, hidden: wrong.take(2).toSet()));
      case Lifeline.extraTime:
        emit(state.copyWith(used: used, secondsLeft: state.secondsLeft + 10));
      case Lifeline.skip:
        emit(_nextState(used: used));
    }
    return true;
  }

  void next() => emit(_nextState());

  GameState _nextState({Set<Lifeline>? used}) => GameState(
    index: state.index + 1,
    secondsLeft: config.secondsFor(state.index + 1),
    used: used ?? state.used,
    answers: state.answers,
    streak: state.streak,
    lives: state.lives,
  );

  /// Counts every open question as unanswered and ends the game.
  void forfeit() {
    final answered = {for (final a in state.answers) a.questionId};
    emit(
      GameState(
        index: config.questions.length,
        secondsLeft: 0,
        lives: state.lives,
        answers: [
          ...state.answers,
          for (final q in config.questions)
            if (!answered.contains(q.id))
              GivenAnswer(
                questionId: q.id,
                picked: null,
                isCorrect: false,
                points: 0,
              ),
        ],
      ),
    );
  }

  @override
  Future<void> close() {
    _timer.cancel();
    return super.close();
  }
}

import 'dart:async';

import 'package:mathsprint/core/core.dart';

import '../../domain/skill.dart';

/// One half of the duel board.
class DuelSide extends Equatable {
  const DuelSide({
    required this.problem,
    required this.options,
    this.score = 0,
    this.missed,
  });

  final Problem problem;
  final List<int> options;
  final int score;

  /// Wrong option just picked; the side is locked while set.
  final int? missed;

  bool get isLocked => missed != null;

  @override
  List<Object?> get props => [problem, options, score, missed];
}

class DuelState extends Equatable {
  const DuelState({required this.sides, required this.target});

  /// Bottom player first, then the top player.
  final List<DuelSide> sides;
  final int target;

  /// Index of the winner, or null while playing.
  int? get winner {
    final index = sides.indexWhere((s) => s.score >= target);
    return index < 0 ? null : index;
  }

  @override
  List<Object?> get props => [sides, target];
}

/// Two players answer independently; the first to reach the target wins.
class DuelCubit extends Cubit<DuelState> {
  DuelCubit({
    required this.skill,
    required this.levels,
    required int target,
    required ProblemFactory factory,
  }) : _factory = factory,
       super(
         DuelState(
           target: target,
           sides: [for (final level in levels) _deal(factory, skill, level, 0)],
         ),
       );

  static const lockTime = Duration(seconds: 2);

  final Skill skill;

  /// Level of each side.
  final List<int> levels;
  final ProblemFactory _factory;
  final List<Timer> _locks = [];

  static DuelSide _deal(
    ProblemFactory factory,
    Skill skill,
    int level,
    int score,
  ) {
    final problem = factory.next(skill, level);
    return DuelSide(
      problem: problem,
      options: factory.options(problem),
      score: score,
    );
  }

  void pick(int side, int option) {
    final current = state.sides[side];
    if (state.winner != null || current.isLocked) return;
    if (option == current.problem.answer) {
      _set(side, _deal(_factory, skill, levels[side], current.score + 1));
      return;
    }
    _set(
      side,
      DuelSide(
        problem: current.problem,
        options: current.options,
        score: current.score,
        missed: option,
      ),
    );
    _locks.add(
      Timer(lockTime, () {
        if (isClosed || state.winner != null) return;
        _set(side, _deal(_factory, skill, levels[side], current.score));
      }),
    );
  }

  void _set(int side, DuelSide value) => emit(
    DuelState(
      target: state.target,
      sides: [for (final (i, s) in state.sides.indexed) i == side ? value : s],
    ),
  );

  @override
  Future<void> close() {
    for (final timer in _locks) {
      timer.cancel();
    }
    return super.close();
  }
}

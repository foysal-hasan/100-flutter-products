import 'package:mathsprint/core/core.dart';

import '../../domain/player.dart';
import '../../domain/run.dart';
import '../train_context.dart';
import 'run_cubit.dart';

/// What a finished run changed.
class RunOutcome extends Equatable {
  const RunOutcome({
    required this.run,
    this.previousBest,
    this.levelBefore,
    this.levelAfter,
  });

  final Run run;
  final Run? previousBest;

  /// Null for runs without a skill.
  final int? levelBefore;
  final int? levelAfter;

  bool get isBest =>
      run.kind.isRanked &&
      run.correct > 0 &&
      (previousBest == null || run.beats(previousBest!));

  int get levelChange => (levelAfter ?? 0) - (levelBefore ?? 0);

  @override
  List<Object?> get props => [run, previousBest, levelBefore, levelAfter];
}

/// Saves a run and moves the player's level.
RunOutcome recordRun(BuildContext context, RunCubit cubit) {
  final config = cubit.config;
  final player = context.readPlayer!;
  final earlier = context.readRuns;
  final skill = config.skill;
  final run = Run(
    id: newId(),
    playerId: player.id,
    kind: config.kind,
    title: config.title,
    skill: skill,
    level: config.level,
    at: DateTime.now(),
    ms: cubit.state.elapsedMs,
    limitSeconds: config.limitSeconds,
    answers: cubit.state.answers,
  );
  context.read<CollectionCubit<Run>>().add(run);
  final best = bestRun(
    earlier,
    kind: run.kind,
    skill: skill,
    level: run.level,
    limitSeconds: run.limitSeconds,
  );
  if (skill == null) return RunOutcome(run: run, previousBest: best);
  final current = player.levelOf(skill);
  final ranked = earlier.where((r) => r.skill == skill && r.kind.isRanked);
  final next = levelAfter(
    run,
    current: current,
    previous: ranked.isEmpty
        ? null
        : ranked.reduce((a, b) => a.at.isAfter(b.at) ? a : b),
  );
  if (next != current) {
    context.read<CollectionCubit<Player>>().update(
      player.withLevel(skill, next),
    );
  }
  return RunOutcome(
    run: run,
    previousBest: best,
    levelBefore: current,
    levelAfter: next,
  );
}

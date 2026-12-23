import 'dart:math';

import 'package:mathsprint/core/core.dart';

import '../domain/daily.dart';
import '../domain/facts.dart';
import '../domain/player.dart';
import '../domain/preset.dart';
import '../domain/run.dart';
import '../domain/skill.dart';
import '../domain/trick.dart';
import 'cubits/prefs_cubit.dart';
import 'cubits/run_cubit.dart';
import 'pages/run_page.dart';

Player? _active(List<Player> players, String? id) =>
    players.where((p) => p.id == id).firstOrNull ?? players.firstOrNull;

/// Data of the active player. `watch` members rebuild the caller.
extension TrainContext on BuildContext {
  List<T> watchAll<T extends Entity>() =>
      watch<CollectionCubit<T>>().state.items;

  List<T> readAll<T extends Entity>() => read<CollectionCubit<T>>().items;

  Player? get watchPlayer =>
      _active(watchAll<Player>(), watch<PrefsCubit>().state.playerId);

  Player? get readPlayer =>
      _active(readAll<Player>(), read<PrefsCubit>().state.playerId);

  /// Runs of the active player, newest first.
  List<Run> get watchRuns {
    final id = watchPlayer?.id;
    return watchAll<Run>().where((r) => r.playerId == id).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
  }

  List<Run> get readRuns {
    final id = readPlayer?.id;
    return readAll<Run>().where((r) => r.playerId == id).toList();
  }

  FactBook get watchFacts => FactBook(watchRuns);
}

/// Entry points into a run.
extension StartRun on BuildContext {
  void startSkill(Skill skill, RunKind kind, {required int level}) {
    final factory = ProblemFactory(Random());
    final seconds = kind == RunKind.sprint
        ? read<PrefsCubit>().state.sprintSeconds
        : 0;
    _open(
      RunConfig(
        kind: kind,
        title: skill.label,
        skill: skill,
        level: level,
        limitSeconds: seconds,
        count: switch (kind) {
          RunKind.marathon => marathonCount,
          RunKind.practice => practiceCount,
          _ => 0,
        },
        next: (_) => factory.next(skill, level),
        rival: bestRun(
          readRuns,
          kind: kind,
          skill: skill,
          level: level,
          limitSeconds: seconds,
        ),
      ),
    );
  }

  void startDaily() {
    final problems = dailySet(DateTime.now());
    _open(
      RunConfig(
        kind: RunKind.daily,
        title: 'Daily set',
        level: 1,
        count: problems.length,
        next: (i) => problems[i],
      ),
    );
  }

  void startPreset(Preset preset) {
    final random = Random();
    final factory = ProblemFactory(random);
    _open(
      RunConfig(
        kind: RunKind.custom,
        title: preset.name,
        level: preset.level,
        limitSeconds: preset.seconds,
        count: preset.count,
        next: (_) => preset.next(factory, random),
      ),
    );
  }

  /// Drills [facts] as multiplication and division.
  void startFacts(String title, List<FactStats> facts) =>
      startProblems(title, FactBook.drill(facts, Random()));

  void startTrick(Trick trick) {
    final random = Random();
    startProblems(trick.title, [
      for (var i = 0; i < practiceCount; i++) trick.drill.next(random),
    ]);
  }

  /// Practice without a clock. Missed problems return.
  void startProblems(String title, List<Problem> problems) {
    if (problems.isEmpty) {
      toast('Nothing to practise here.');
      return;
    }
    _open(
      RunConfig(
        kind: RunKind.practice,
        title: title,
        level: 1,
        count: problems.length,
        next: (i) => problems[i],
      ),
    );
  }

  void _open(RunConfig config) => push<void>(RunPage(config: config));
}

/// Snack bar with an undo action.
void showUndo(BuildContext context, String message, VoidCallback onUndo) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: false,
          action: SnackBarAction(label: 'Undo', onPressed: onUndo),
        ),
      );

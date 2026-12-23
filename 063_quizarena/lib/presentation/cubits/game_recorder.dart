import 'package:quizarena/core/core.dart';

import '../../domain/duel.dart';
import '../../domain/game_record.dart';
import 'game_cubit.dart';
import 'player_cubit.dart';

/// Stores a finished game and pays its rewards.
class GameRecorder {
  const GameRecorder({
    required this.games,
    required this.duels,
    required this.player,
  });

  factory GameRecorder.of(BuildContext context) => GameRecorder(
    games: context.read<CollectionCubit<GameRecord>>(),
    duels: context.read<CollectionCubit<Duel>>(),
    player: context.read<PlayerCubit>(),
  );

  /// Time until an opponent answers a new duel.
  static const _replyIn = Duration(minutes: 2);

  final CollectionCubit<GameRecord> games;
  final CollectionCubit<Duel> duels;
  final PlayerCubit player;

  GameRecord save(GameCubit game) {
    final config = game.config;
    final now = DateTime.now();
    final record = GameRecord(
      id: newId(),
      mode: config.mode,
      label: config.label,
      category: config.category,
      refId: config.refId,
      playedAt: now,
      seconds: now.difference(game.startedAt).inSeconds,
      answers: game.state.answers,
    );
    games.add(record);
    if (record.coins > 0) {
      player.change((p) => p.copyWith(coins: p.coins + record.coins));
    }
    if (config.mode == GameMode.duel) {
      final duel = duels.byId(config.refId);
      if (duel != null) {
        duels.update(
          duel.play(
            [for (final a in record.answers) a.points],
            now,
            replyIn: _replyIn,
          ),
        );
      }
    }
    return record;
  }
}

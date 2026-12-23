import 'package:quizarena/core/core.dart';

import '../../domain/player.dart';

/// The signed-in player's wallet, stored as a single-record collection.
class PlayerCubit extends CollectionCubit<Player> {
  PlayerCubit(super.repository);

  static const _starter = Player(
    id: 'me',
    coins: 60,
    lifelines: {
      Lifeline.fiftyFifty: 2,
      Lifeline.extraTime: 2,
      Lifeline.skip: 1,
    },
  );

  Player get player => items.firstOrNull ?? _starter;

  /// Creates the wallet of a new account.
  @override
  Future<void> load() async {
    await super.load();
    if (!isClosed && state.status == LoadStatus.ready && items.isEmpty) {
      await add(_starter);
    }
  }

  Future<void> change(Player Function(Player player) change) async {
    final next = change(player);
    if (items.isNotEmpty && next != player) await update(next);
  }
}

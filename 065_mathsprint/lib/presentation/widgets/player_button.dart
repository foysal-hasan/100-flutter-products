import 'package:mathsprint/core/core.dart';

import '../pages/players_page.dart';
import '../train_context.dart';
import 'style.dart';

/// Active player in the app bar. Opens the player list.
class PlayerButton extends StatelessWidget {
  const PlayerButton({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watchPlayer;
    if (player == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 12, left: 4),
      child: Tooltip(
        message: 'Players',
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => context.push<void>(const PlayersPage()),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: PlayerAvatar(
              icon: player.icon,
              color: player.color,
              size: 36,
            ),
          ),
        ),
      ),
    );
  }
}

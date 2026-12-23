import 'package:mathsprint/core/core.dart';

import '../../domain/daily.dart';
import '../../domain/player.dart';
import '../../domain/run.dart';
import '../cubits/prefs_cubit.dart';
import '../train_context.dart';
import '../widgets/style.dart';
import 'player_form_page.dart';

/// Switches between the people who share this device.
class PlayersPage extends StatelessWidget {
  const PlayersPage({super.key});

  void _select(BuildContext context, Player player) {
    context.read<PrefsCubit>().change(playerId: player.id);
    context
      ..pop<void>()
      ..toast('${player.name} is training now');
  }

  @override
  Widget build(BuildContext context) {
    final players = context.watchAll<Player>();
    final active = context.watchPlayer;
    final runs = context.watchAll<Run>();
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: const Text('Players')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            'Everyone keeps their own levels, records and tables.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          for (final player in players)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _PlayerCard(
                player: player,
                isActive: player.id == active?.id,
                week: runsThisWeek(
                  runs.where((r) => r.playerId == player.id),
                  now,
                ),
                onTap: () => _select(context, player),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: FilledButton(
          onPressed: players.length < Player.maxPlayers
              ? () => context.push<void>(const PlayerFormPage())
              : null,
          child: Text(
            players.length < Player.maxPlayers
                ? 'Add player'
                : 'Six players at most',
          ),
        ),
      ),
    );
  }
}

class _PlayerCard extends StatelessWidget {
  const _PlayerCard({
    required this.player,
    required this.isActive,
    required this.week,
    required this.onTap,
  });

  final Player player;
  final bool isActive;
  final int week;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    shape: isActive
        ? RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: Color(player.color), width: 2),
          )
        : null,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
        child: Row(
          spacing: 14,
          children: [
            PlayerAvatar(icon: player.icon, color: player.color, size: 54),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(player.name, style: context.text.titleLarge),
                  Text(
                    '$week of ${player.weeklyGoal} runs this week',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (isActive) const Pill('Active', icon: Icons.check_rounded),
            IconButton(
              tooltip: 'Edit ${player.name}',
              onPressed: () =>
                  context.push<void>(PlayerFormPage(player: player)),
              icon: const Icon(Icons.edit_outlined, size: 20),
            ),
          ],
        ),
      ),
    ),
  );
}

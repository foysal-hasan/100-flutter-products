import 'package:mathsprint/core/core.dart';

import '../../domain/duel.dart';
import '../../domain/player.dart';
import '../../domain/skill.dart';
import '../train_context.dart';
import '../widgets/style.dart';
import 'duel_page.dart';
import 'player_form_page.dart';

/// Chooses two players and what they compete in.
class DuelSetupPage extends StatefulWidget {
  const DuelSetupPage({super.key});

  @override
  State<DuelSetupPage> createState() => _DuelSetupPageState();
}

class _DuelSetupPageState extends State<DuelSetupPage> {
  Skill _skill = Skill.multiplication;
  int _target = 10;
  String? _firstId;
  String? _secondId;

  @override
  Widget build(BuildContext context) {
    final players = context.watchAll<Player>();
    if (players.length < 2) {
      return Scaffold(
        appBar: AppBar(title: const Text('Duel')),
        body: EmptyState(
          icon: Icons.people_alt_rounded,
          title: 'A duel needs two players',
          actionLabel: 'Add player',
          onAction: () => context.push<void>(const PlayerFormPage()),
        ),
      );
    }
    final active = context.watchPlayer!;
    final first = players.where((p) => p.id == _firstId).firstOrNull ?? active;
    final second =
        players
            .where((p) => p.id == _secondId && p.id != first.id)
            .firstOrNull ??
        players.firstWhere((p) => p.id != first.id);
    final duels = context.watchAll<DuelResult>();
    final (won, lost) = headToHead(duels, first.id, second.id);
    return Scaffold(
      appBar: AppBar(title: const Text('Duel')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
            child: Row(
              children: [
                Expanded(child: _Side(player: first)),
                Text(
                  '$won : $lost',
                  semanticsLabel: '$won wins to $lost',
                  style: context.text.displaySmall,
                ),
                Expanded(child: _Side(player: second)),
              ],
            ),
          ),
          for (final (title, picked, other, onPick) in [
            (
              'Bottom half',
              first,
              second,
              (Player p) => setState(() => _firstId = p.id),
            ),
            (
              'Top half',
              second,
              first,
              (Player p) => setState(() => _secondId = p.id),
            ),
          ]) ...[
            SectionHeader(title),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final player in players)
                  if (player.id != other.id)
                    ChoiceChip(
                      avatar: PlayerAvatar(
                        icon: player.icon,
                        color: player.color,
                        size: 24,
                      ),
                      label: Text(
                        player.name,
                        style: TextStyle(
                          color: player.id == picked.id
                              ? context.colors.onPrimary
                              : context.colors.onSurface,
                        ),
                      ),
                      selected: player.id == picked.id,
                      onSelected: (_) => onPick(player),
                    ),
              ],
            ),
          ],
          const SectionHeader('Skill'),
          ChoiceChips<Skill>(
            values: Skill.values,
            selected: _skill,
            labelOf: (s) => s.label,
            onSelected: (s) => setState(() => _skill = s),
          ),
          const SectionHeader('First to'),
          ChoiceChips<int>(
            values: const [5, 10, 15],
            selected: _target,
            labelOf: (n) => '$n points',
            onSelected: (n) => setState(() => _target = n),
          ),
          const SizedBox(height: 18),
          Text(
            'Put the phone between you. Each player gets problems at their own '
            'level, so the duel stays fair. A wrong answer locks you for two '
            'seconds.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: FilledButton(
          onPressed: () => context.push<void>(
            DuelPage(
              first: first,
              second: second,
              skill: _skill,
              target: _target,
            ),
          ),
          child: const Text('Start duel'),
        ),
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 8,
    children: [
      PlayerAvatar(icon: player.icon, color: player.color, size: 64),
      Text(player.name, style: context.text.titleMedium),
    ],
  );
}

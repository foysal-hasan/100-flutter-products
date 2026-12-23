import 'dart:math';

import 'package:mathsprint/core/core.dart';

import '../../domain/duel.dart';
import '../../domain/player.dart';
import '../../domain/skill.dart';
import '../cubits/duel_cubit.dart';
import '../widgets/style.dart';

/// Split screen; the top half is turned towards the second player.
class DuelPage extends StatelessWidget {
  const DuelPage({
    super.key,
    required this.first,
    required this.second,
    required this.skill,
    required this.target,
  });

  final Player first;
  final Player second;
  final Skill skill;
  final int target;

  void _save(BuildContext context, DuelState state) =>
      context.read<CollectionCubit<DuelResult>>().add(
        DuelResult(
          id: newId(),
          firstId: first.id,
          secondId: second.id,
          firstScore: state.sides[0].score,
          secondScore: state.sides[1].score,
          at: DateTime.now(),
        ),
      );

  @override
  Widget build(BuildContext context) => BlocProvider<DuelCubit>(
    create: (_) => DuelCubit(
      skill: skill,
      target: target,
      levels: [first.levelOf(skill), second.levelOf(skill)],
      factory: ProblemFactory(Random()),
    ),
    child: BlocConsumer<DuelCubit, DuelState>(
      listenWhen: (a, b) => a.winner == null && b.winner != null,
      listener: _save,
      builder: (context, state) => Scaffold(
        body: Column(
          children: [
            Expanded(
              child: RotatedBox(
                quarterTurns: 2,
                child: _Half(index: 1, player: second, state: state),
              ),
            ),
            _Divider(state: state, players: [first, second]),
            Expanded(
              child: _Half(index: 0, player: first, state: state),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Rope between the halves, shifted towards the leader, with a close button.
class _Divider extends StatelessWidget {
  const _Divider({required this.state, required this.players});

  final DuelState state;
  final List<Player> players;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFF111827),
    child: SizedBox(
      height: 44,
      child: Row(
        children: [
          IconButton(
            tooltip: 'End duel',
            onPressed: () => context.pop<void>(),
            icon: const Icon(Icons.close_rounded, color: Colors.white),
          ),
          for (final i in const [0, 1]) ...[
            Expanded(
              child: LinearProgressIndicator(
                value: state.sides[i].score / state.target,
                minHeight: 12,
                borderRadius: BorderRadius.circular(4),
                color: Color(players[i].color),
                backgroundColor: Colors.white24,
              ),
            ),
            const SizedBox(width: 12),
          ],
        ],
      ),
    ),
  );
}

class _Half extends StatelessWidget {
  const _Half({required this.index, required this.player, required this.state});

  final int index;
  final Player player;
  final DuelState state;

  @override
  Widget build(BuildContext context) {
    final side = state.sides[index];
    final winner = state.winner;
    final color = Color(player.color);
    final dark = context.colors.brightness == Brightness.dark;
    return ColoredBox(
      color: Color.alphaBlend(
        color.withValues(alpha: dark ? 0.24 : 0.12),
        context.colors.surface,
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          children: [
            Row(
              spacing: 10,
              children: [
                PlayerAvatar(icon: player.icon, color: player.color, size: 36),
                Expanded(
                  child: Text(player.name, style: context.text.titleMedium),
                ),
                Text('${side.score}', style: context.text.headlineMedium),
              ],
            ),
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    winner == null
                        ? side.problem.text
                        : winner == index
                        ? 'You win'
                        : 'Next time',
                    style: context.text.displayMedium,
                  ),
                ),
              ),
            ),
            if (winner == null)
              Row(
                spacing: 8,
                children: [
                  for (final option in side.options)
                    Expanded(
                      child: _OptionKey(
                        value: option,
                        color: color,
                        isMissed: side.missed == option,
                        onTap: side.isLocked
                            ? null
                            : () =>
                                  context.read<DuelCubit>().pick(index, option),
                      ),
                    ),
                ],
              )
            else
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => context.pop<void>(),
                  child: const Text('Done'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OptionKey extends StatelessWidget {
  const _OptionKey({
    required this.value,
    required this.color,
    required this.isMissed,
    required this.onTap,
  });

  final int value;
  final Color color;
  final bool isMissed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onTap == null && !isMissed ? 0.4 : 1,
    child: Material(
      color: isMissed ? const Color(0xFF111827) : color,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: SizedBox(
          height: 72,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$value',
                style: context.text.headlineMedium?.copyWith(
                  color: Colors.white,
                  decoration: isMissed ? TextDecoration.lineThrough : null,
                  decorationColor: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

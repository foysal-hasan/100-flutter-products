import 'package:quizarena/core/core.dart';

import '../../domain/player.dart';
import 'category_style.dart';

enum AnswerStatus { idle, correct, wrong, faded }

class AnswerTile extends StatelessWidget {
  const AnswerTile({
    super.key,
    required this.letter,
    required this.label,
    required this.status,
    this.onTap,
  });

  final String letter;
  final String label;
  final AnswerStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fill = switch (status) {
      AnswerStatus.correct => const Color(0xFF15803D),
      AnswerStatus.wrong => const Color(0xFFB91C1C),
      _ => null,
    };
    final ink = fill == null ? context.colors.onSurface : Colors.white;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: status == AnswerStatus.faded ? 0.4 : 1,
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        onTap: onTap,
        color: fill,
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fill == null
                    ? context.colors.primary.withValues(alpha: 0.18)
                    : Colors.white24,
                borderRadius: BorderRadius.circular(10),
              ),
              child: switch (status) {
                AnswerStatus.correct => Icon(Icons.check_rounded, color: ink),
                AnswerStatus.wrong => Icon(Icons.close_rounded, color: ink),
                _ => Text(letter, style: context.text.titleSmall),
              },
            ),
            Expanded(
              child: Text(
                label,
                style: context.text.titleMedium?.copyWith(color: ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

IconData lifelineIcon(Lifeline lifeline) => switch (lifeline) {
  Lifeline.fiftyFifty => Icons.join_inner_rounded,
  Lifeline.extraTime => Icons.more_time_rounded,
  Lifeline.skip => Icons.skip_next_rounded,
};

class LifelineBar extends StatelessWidget {
  const LifelineBar({
    super.key,
    required this.player,
    required this.used,
    required this.onUse,
  });

  final Player player;
  final Set<Lifeline> used;
  final ValueChanged<Lifeline> onUse;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      for (final lifeline in Lifeline.values)
        Expanded(
          child: _LifelineButton(
            lifeline: lifeline,
            stock: player.stockOf(lifeline),
            onTap: used.contains(lifeline) || player.stockOf(lifeline) == 0
                ? null
                : () => onUse(lifeline),
          ),
        ),
    ],
  );
}

class _LifelineButton extends StatelessWidget {
  const _LifelineButton({
    required this.lifeline,
    required this.stock,
    required this.onTap,
  });

  final Lifeline lifeline;
  final int stock;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onTap == null ? 0.4 : 1,
    child: AppCard(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(lifelineIcon(lifeline), color: context.colors.tertiary),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${lifeline.label}  x$stock',
              style: context.text.labelLarge,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Seconds left as a ring that turns red near the end.
class CountdownRing extends StatelessWidget {
  const CountdownRing({super.key, required this.left, required this.total});

  final int left;
  final int total;

  @override
  Widget build(BuildContext context) {
    final color = left <= 5 ? badColor : context.colors.tertiary;
    return SizedBox.square(
      dimension: 56,
      child: Stack(
        fit: StackFit.expand,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(end: (left / total).clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 400),
            builder: (_, value, _) => CircularProgressIndicator(
              value: value,
              strokeWidth: 6,
              strokeCap: StrokeCap.round,
              color: color,
              backgroundColor: color.withValues(alpha: 0.2),
            ),
          ),
          Center(
            child: Text(
              '$left',
              semanticsLabel: '$left seconds left',
              style: context.text.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}

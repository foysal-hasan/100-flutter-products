import 'package:forumly/core/core.dart';

/// Up and down arrows around a score, in one rounded capsule.
class VoteControl extends StatelessWidget {
  const VoteControl({
    super.key,
    required this.score,
    required this.vote,
    required this.onVote,
  });

  final int score;
  final int vote;

  /// Receives 1 or -1. Null disables voting.
  final ValueChanged<int>? onVote;

  @override
  Widget build(BuildContext context) {
    final tone = switch (vote) {
      1 => context.colors.tertiary,
      -1 => context.colors.primary,
      _ => context.colors.onSurfaceVariant,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: vote == 0
            ? context.colors.onSurface.withValues(alpha: 0.05)
            : tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Arrow(
            icon: Icons.arrow_upward_rounded,
            tooltip: 'Upvote',
            color: vote == 1 ? tone : context.colors.onSurfaceVariant,
            onPressed: onVote == null ? null : () => onVote!(1),
          ),
          Text(
            Fmt.compact(score),
            style: context.text.labelLarge?.copyWith(
              color: vote == 0 ? context.colors.onSurface : tone,
            ),
          ),
          _Arrow(
            icon: Icons.arrow_downward_rounded,
            tooltip: 'Downvote',
            color: vote == -1 ? tone : context.colors.onSurfaceVariant,
            onPressed: onVote == null ? null : () => onVote!(-1),
          ),
        ],
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    visualDensity: VisualDensity.compact,
    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
    padding: EdgeInsets.zero,
    onPressed: onPressed,
    icon: Icon(
      icon,
      size: 18,
      color: onPressed == null ? context.colors.outlineVariant : color,
    ),
  );
}

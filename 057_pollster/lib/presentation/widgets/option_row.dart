import 'package:pollster/core/core.dart';

/// One answer. Fills with [share] once results are visible.
class OptionRow extends StatelessWidget {
  const OptionRow({
    super.key,
    required this.label,
    required this.color,
    this.share,
    this.votes,
    this.chosen = false,
    this.rank,
    this.isWinner = false,
    this.onTap,
  });

  final String label;
  final Color color;

  /// Null while the numbers are hidden.
  final double? share;
  final int? votes;
  final bool chosen;

  /// Position in the user's ranking, from 1.
  final int? rank;
  final bool isWinner;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = isDark ? Color.lerp(color, Colors.white, 0.45)! : color;
    return Semantics(
      button: onTap != null,
      selected: chosen,
      child: Material(
        color: context.colors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: chosen ? ink : context.colors.outlineVariant,
            width: chosen ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              if (share != null)
                Positioned.fill(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: share!.clamp(0.0, 1.0)),
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.easeOutCubic,
                    builder: (_, t, _) => FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: t,
                      child: ColoredBox(
                        color: ink.withValues(alpha: chosen ? 0.3 : 0.14),
                      ),
                    ),
                  ),
                ),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 54),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      if (rank != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: CircleAvatar(
                            radius: 13,
                            backgroundColor: ink,
                            child: Text(
                              '$rank',
                              style: context.text.labelMedium?.copyWith(
                                color: isDark ? Colors.black : Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        )
                      else if (chosen)
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Icon(
                            Icons.check_circle_rounded,
                            size: 20,
                            color: ink,
                          ),
                        ),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleMedium,
                        ),
                      ),
                      if (isWinner)
                        const Padding(
                          padding: EdgeInsets.only(left: 6),
                          child: Icon(
                            Icons.emoji_events_rounded,
                            size: 18,
                            color: Color(0xFFD69E00),
                          ),
                        ),
                      if (share != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                Fmt.percent(share!),
                                style: context.text.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (votes != null)
                                Text(
                                  Fmt.number(votes!),
                                  style: context.text.labelSmall?.copyWith(
                                    color: context.colors.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

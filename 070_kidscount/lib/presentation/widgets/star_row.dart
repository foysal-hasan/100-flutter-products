import 'package:kidscount/core/core.dart';

import '../family_context.dart';

/// Three stars, some of them earned.
class StarRow extends StatelessWidget {
  const StarRow(this.stars, {super.key, required this.size, this.emptyColor});

  final int stars;
  final double size;
  final Color? emptyColor;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$stars of 3 stars',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Icon(
            Icons.star_rounded,
            size: size,
            color: i < stars
                ? Play.star
                : emptyColor ??
                      context.colors.onSurface.withValues(alpha: 0.18),
          ),
      ],
    ),
  );
}

/// Stars a child can spend.
class StarPurse extends StatelessWidget {
  const StarPurse(this.stars, {super.key});

  final int stars;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$stars stars to spend',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: context.colors.outlineVariant, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: Play.star, size: 26),
          const SizedBox(width: 4),
          Text('$stars', style: context.text.titleLarge),
        ],
      ),
    ),
  );
}

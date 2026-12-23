import 'package:amora/core/core.dart';

import '../../domain/compatibility.dart';

/// Ring with the match score.
class ScoreBadge extends StatelessWidget {
  const ScoreBadge(this.match, {super.key, this.size = 56});

  final Compatibility match;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${match.score} percent match',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLowest,
        shape: BoxShape.circle,
      ),
      child: ProgressRing(
        size: size,
        thickness: size * 0.1,
        color: context.colors.primary,
        value: match.score / 100,
        child: Text('${match.score}', style: context.text.titleMedium),
      ),
    ),
  );
}

/// Why two people fit, or how to find out.
class ReasonsCard extends StatelessWidget {
  const ReasonsCard({super.key, required this.match, this.onTakeQuiz});

  final Compatibility? match;
  final VoidCallback? onTakeQuiz;

  @override
  Widget build(BuildContext context) {
    final match = this.match;
    if (match == null) {
      return AppCard(
        onTap: onTakeQuiz,
        child: Row(
          spacing: 14,
          children: [
            Icon(Icons.auto_awesome_rounded, color: context.colors.tertiary),
            const Expanded(
              child: Text('Answer four quiz questions to see how you fit.'),
            ),
          ],
        ),
      );
    }
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          ScoreBadge(match, size: 60),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Text('Why you might click', style: context.text.titleMedium),
                if (match.reasons.isEmpty)
                  const Text('Opposites, mostly. That can be fun too.'),
                for (final reason in match.reasons.take(4))
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: context.colors.primary,
                        ),
                      ),
                      Expanded(
                        child: Text(reason, style: context.text.bodyMedium),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:forumly/core/core.dart';

/// A small nested conversation drawn in the app's own reply style.
class ConversationArtwork extends StatelessWidget {
  const ConversationArtwork({super.key, this.showScore = true});

  final bool showScore;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: ColoredBox(
      color: context.colors.primary.withValues(alpha: 0.1),
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 342,
          height: showScore ? 560 : 190,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: showScore ? 18 : 12,
              children: [
                const _Bubble(
                  name: 'Ines Moreau',
                  text: 'How do you read a large codebase?',
                  score: '44',
                ),
                if (showScore)
                  const _Bubble(
                    name: 'Sara Haddad',
                    text: 'Tests first. They tell you what matters.',
                    score: '48',
                    indent: 22,
                  ),
                const _Bubble(
                  name: 'Alex Morgan',
                  text: 'Follow one button down to the database.',
                  score: '61',
                  indent: 22,
                  isAnswer: true,
                ),
                if (showScore) ...[
                  const _Bubble(
                    name: 'Ines Moreau',
                    text: 'Did two today. It feels smaller already.',
                    score: '8',
                    indent: 44,
                  ),
                  const _Bubble(
                    name: 'Kofi Mensah',
                    text: 'Draw it on paper while you go.',
                    score: '5',
                    indent: 66,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.name,
    required this.text,
    required this.score,
    this.indent = 0,
    this.isAnswer = false,
  });

  final String name;
  final String text;
  final String score;
  final double indent;
  final bool isAnswer;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: indent),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          width: isAnswer ? 2 : 1,
          color: isAnswer
              ? const Color(0xFF16A34A)
              : context.colors.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Avatar(name, size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall,
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              Icon(
                isAnswer
                    ? Icons.check_circle_rounded
                    : Icons.arrow_upward_rounded,
                size: 18,
                color: isAnswer
                    ? const Color(0xFF16A34A)
                    : context.colors.tertiary,
              ),
              Text(score, style: context.text.labelMedium),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Communities as a loose cluster of badges.
class CommunitiesArtwork extends StatelessWidget {
  const CommunitiesArtwork({super.key});

  static const _tiles = [
    (Icons.palette_rounded, Color(0xFFDB2777), 'Design'),
    (Icons.code_rounded, Color(0xFF2563EB), 'Coding'),
    (Icons.local_florist_rounded, Color(0xFF0F8A6B), 'Growers'),
    (Icons.ramen_dining_rounded, Color(0xFFC2410C), 'Cooking'),
    (Icons.science_rounded, Color(0xFFB45309), 'Science'),
    (Icons.headphones_rounded, Color(0xFFDC2626), 'Music'),
  ];

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: ColoredBox(
      color: context.colors.tertiary.withValues(alpha: 0.12),
      child: FittedBox(
        child: SizedBox(
          width: 340,
          height: 540,
          child: Center(
            child: Wrap(
              spacing: 44,
              runSpacing: 36,
              children: [
                for (final (i, (icon, color, label)) in _tiles.indexed)
                  Transform.translate(
                    offset: Offset(0, i.isOdd ? 18 : 0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 92,
                          height: 92,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Icon(icon, size: 46, color: Colors.white),
                        ),
                        const SizedBox(height: 8),
                        Text(label, style: context.text.labelLarge),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

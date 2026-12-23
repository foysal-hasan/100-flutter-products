import 'package:hirely/core/core.dart';

/// Overlapping job cards with match rings, for onboarding and sign-in.
class MatchArt extends StatelessWidget {
  const MatchArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xFF1D4ED8)),
      child: LayoutBuilder(
        builder: (context, box) {
          final compact = box.maxHeight < 260;
          final cards = [
            (0.92, 'Mobile Engineer', const Color(0xFF34D399), -0.05),
            (0.74, 'Product Designer', const Color(0xFFFCD34D), 0.04),
            (0.61, 'Data Analyst', const Color(0xFFF9A8D4), -0.03),
          ].take(compact ? 1 : 3).toList();
          return Stack(
            children: [
              Positioned(
                right: -60,
                top: -60,
                child: CircleAvatar(
                  radius: 120,
                  backgroundColor: Colors.white.withValues(alpha: 0.07),
                ),
              ),
              Positioned(
                left: -40,
                bottom: -50,
                child: CircleAvatar(
                  radius: 90,
                  backgroundColor: const Color(
                    0xFFFCD34D,
                  ).withValues(alpha: 0.18),
                ),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 18,
                  children: [
                    for (final (score, title, color, angle) in cards)
                      Transform.rotate(
                        angle: angle,
                        child: _Card(score: score, title: title, color: color),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.score, required this.title, required this.color});

  final double score;
  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 264,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      spacing: 14,
      children: [
        ProgressRing(
          value: score,
          size: 54,
          thickness: 7,
          color: color,
          child: Text(
            '${(score * 100).round()}',
            style: context.text.titleMedium?.copyWith(
              color: const Color(0xFF0F172A),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 9,
            children: [
              Text(
                title,
                maxLines: 1,
                style: context.text.titleSmall?.copyWith(
                  color: const Color(0xFF0F172A),
                ),
              ),
              Row(
                spacing: 6,
                children: [
                  for (final width in [46.0, 32.0, 40.0])
                    Container(
                      width: width,
                      height: 10,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(5),
                      ),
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

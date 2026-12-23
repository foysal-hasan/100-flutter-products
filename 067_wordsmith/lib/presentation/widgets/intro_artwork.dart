import 'package:wordsmith/core/core.dart';

import 'editorial.dart';

/// Onboarding illustration: a dictionary page.
class EntryArtwork extends StatelessWidget {
  const EntryArtwork({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.colors.primary.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
    ),
    alignment: Alignment.center,
    padding: const EdgeInsets.all(22),
    child: Transform.rotate(
      angle: -0.035,
      child: FittedBox(
        child: SizedBox(
          width: 290,
          child: AppCard(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Divider(thickness: 2, color: context.colors.onSurface),
                const SizedBox(height: 12),
                const Kicker('Noun'),
                Text('Petrichor', style: context.text.displaySmall),
                Text(
                  'PET-rih-kor',
                  style: context.text.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'The pleasant smell of rain falling on dry ground.',
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 14),
                const PullQuote('Petrichor rose from the garden.'),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Onboarding illustration: growing gaps between reviews.
class IntervalArtwork extends StatelessWidget {
  const IntervalArtwork({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.colors.tertiary.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
    ),
    padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 12,
      children: [
        for (final (i, label) in const [
          '1 day',
          '3 days',
          '1 week',
          '3 weeks',
          '2 months',
        ].indexed)
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: FractionallySizedBox(
                    heightFactor: 0.2 + i * 0.19,
                    widthFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: context.colors.primary.withValues(
                          alpha: 0.3 + i * 0.17,
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                FittedBox(child: Text(label, style: context.text.labelMedium)),
              ],
            ),
          ),
      ],
    ),
  );
}

/// Sign-in header: scattered headwords.
class MastheadArtwork extends StatelessWidget {
  const MastheadArtwork({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Divider(thickness: 3, color: context.colors.onSurface),
      Expanded(
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('Wordsmith', style: context.text.displayLarge),
          ),
        ),
      ),
      Divider(color: context.colors.onSurface),
      const SizedBox(height: 8),
      Text(
        'lucid, lyrical, laconic, luminous',
        textAlign: TextAlign.center,
        style: context.text.bodyLarge?.copyWith(fontStyle: FontStyle.italic),
      ),
      const SizedBox(height: 8),
      Divider(color: context.colors.onSurface),
    ],
  );
}

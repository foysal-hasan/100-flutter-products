import 'package:meetly/core/core.dart';

/// A topic clock with captured results, in the style of the live view.
class LiveArtwork extends StatelessWidget {
  const LiveArtwork({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          context.colors.primary,
          Color.lerp(context.colors.primary, context.colors.tertiary, 0.35)!,
        ],
      ),
      borderRadius: BorderRadius.circular(28),
    ),
    child: Center(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            AppCard(
              child: Row(
                children: [
                  ProgressRing(
                    value: 0.64,
                    size: compact ? 64 : 88,
                    thickness: 8,
                    child: Text(
                      '07:12',
                      style: compact
                          ? context.text.titleSmall
                          : context.text.titleLarge,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pricing tiers', style: context.text.titleLarge),
                        Text(
                          'Led by Nadia',
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!compact)
              for (final (icon, text, name) in const [
                (
                  Icons.gavel_rounded,
                  'Launch with two paid tiers',
                  'Nadia Brandt',
                ),
                (
                  Icons.task_alt_rounded,
                  'Draft the pricing page by Friday',
                  'Kenji Sato',
                ),
              ])
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: AppCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Icon(icon, color: context.colors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(text, style: context.text.titleSmall),
                        ),
                        const SizedBox(width: 8),
                        Avatar(name, size: 30),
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

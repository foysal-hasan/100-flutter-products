import 'package:calendo/core/core.dart';

/// Illustration of a planned day built from the app's own event blocks.
class PlannedDayArtwork extends StatelessWidget {
  const PlannedDayArtwork({super.key, this.compact = false});

  /// Shorter version for the sign-in header.
  final bool compact;

  static const _blocks = [
    ('Team stand-up', 0.0, 0.7, 0.0, 1.0, Color(0xFF2563EB)),
    ('Lunch with Imani', 1.0, 1.0, 0.0, 0.62, Color(0xFFDB2777)),
    ('Climbing', 1.4, 1.2, 0.65, 0.35, Color(0xFF10B981)),
    ('Pick up the keys', 2.9, 0.8, 0.0, 1.0, Color(0xFFF97316)),
  ];

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
    decoration: BoxDecoration(
      color: context.colors.primary,
      borderRadius: BorderRadius.circular(28),
    ),
    child: Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final hour = compact ? 46.0 : constraints.maxHeight / 4.4;
          final width = constraints.maxWidth - 76;
          return Stack(
            children: [
              for (var i = 0; i < 5; i++)
                Positioned(
                  top: 18 + i * hour,
                  left: 16,
                  right: 16,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 36,
                        child: Text(
                          '${(9 + i).toString().padLeft(2, '0')}:00',
                          style: context.text.labelSmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(child: Divider()),
                    ],
                  ),
                ),
              for (final (title, top, span, left, share, color) in _blocks)
                Positioned(
                  top: 26 + top * hour,
                  left: 60 + left * width,
                  width: share * width - 4,
                  height: span * hour - 4,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(10, 6, 6, 0),
                    decoration: BoxDecoration(
                      color: Color.alphaBlend(
                        color.withValues(alpha: 0.2),
                        context.colors.surfaceContainerLow,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border(left: BorderSide(color: color, width: 4)),
                    ),
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelMedium,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}

/// The sentence-to-event idea of quick add, as a picture.
class QuickAddArtwork extends StatelessWidget {
  const QuickAddArtwork({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: context.colors.tertiary.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(28),
    ),
    child: Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            AppCard(
              child: Text(
                'Lunch with Imani friday 1pm at Fern & Fig',
                style: context.text.titleMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Icon(
                Icons.arrow_downward_rounded,
                color: context.colors.tertiary,
                size: 32,
              ),
            ),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Lunch with Imani', style: context.text.titleLarge),
                  const SizedBox(height: 12),
                  const Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Pill('Friday', icon: Icons.event_rounded),
                      Pill('13:00 – 14:00', icon: Icons.schedule_rounded),
                      Pill('Fern & Fig', icon: Icons.place_outlined),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

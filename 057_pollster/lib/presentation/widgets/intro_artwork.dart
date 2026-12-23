import 'package:pollster/core/core.dart';

import 'option_row.dart';

/// A finished poll in the app's own style.
class PollArtwork extends StatelessWidget {
  const PollArtwork({super.key, this.compact = false});

  /// Leaves out the headline, for the sign-in header.
  final bool compact;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: ColoredBox(
      color: context.colors.primary,
      child: CustomPaint(
        painter: const _RaysPainter(Colors.white),
        child: FittedBox(
          child: SizedBox(
            width: 342,
            height: compact ? 172 : 540,
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!compact) ...[
                    Text(
                      'Window or aisle?',
                      style: context.text.headlineLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 22),
                  ],
                  const OptionRow(
                    label: 'Window',
                    color: Color(0xFF0E7490),
                    share: 0.61,
                    chosen: true,
                  ),
                  const SizedBox(height: 12),
                  const OptionRow(
                    label: 'Aisle',
                    color: Color(0xFF0E7490),
                    share: 0.32,
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 12),
                    const OptionRow(
                      label: 'The wing, outside',
                      color: Color(0xFF0E7490),
                      share: 0.07,
                    ),
                    const SizedBox(height: 22),
                    Text(
                      '1,865 votes so far',
                      style: context.text.titleMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Soft diagonal bands behind the poll.
class _RaysPainter extends CustomPainter {
  const _RaysPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: 0.09);
    for (var i = 0; i < 5; i++) {
      final x = size.width * (i * 0.42 - 0.5);
      canvas.drawPath(
        Path()
          ..moveTo(x, size.height)
          ..lineTo(x + size.height * 0.6, 0)
          ..lineTo(x + size.height * 0.6 + size.width * 0.16, 0)
          ..lineTo(x + size.width * 0.16, size.height)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => old.color != color;
}

/// Ranked choices moving up and down.
class RankingArtwork extends StatelessWidget {
  const RankingArtwork({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: ColoredBox(
      color: context.colors.tertiary.withValues(alpha: 0.35),
      child: FittedBox(
        child: SizedBox(
          width: 342,
          height: 540,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final (i, (label, icon)) in const [
                  ('Cinnamon roll', Icons.bakery_dining_rounded),
                  ('Croissant', Icons.breakfast_dining_rounded),
                  ('Danish', Icons.cookie_rounded),
                ].indexed)
                  Padding(
                    padding: EdgeInsets.fromLTRB(i * 18, 0, 36 - i * 18, 18),
                    child: Row(
                      children: [
                        Text(
                          '${i + 1}',
                          style: context.text.displayMedium?.copyWith(
                            color: context.colors.primary,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: context.colors.surface,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Icon(icon, color: const Color(0xFFEA580C)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    label,
                                    style: context.text.titleMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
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

import 'package:keysafe/core/core.dart';

import 'generated_text.dart';

/// Shield over a generated password.
class ShieldArtwork extends StatelessWidget {
  const ShieldArtwork({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: ColoredBox(
      color: const Color(0xFF172554),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: _RingPainter()),
          Padding(
            padding: const EdgeInsets.all(20),
            child: FittedBox(
              child: Column(
                children: [
                  Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      borderRadius: BorderRadius.circular(36),
                    ),
                    child: const Icon(
                      Icons.shield_rounded,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const GeneratedText('mR4&tq9!Lw2#Kz'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.42);
    for (var i = 1; i <= 7; i++) {
      canvas.drawCircle(
        center,
        size.longestSide * 0.09 * i,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = const Color(0xFF93C5FD).withValues(alpha: 0.26 - i * 0.03),
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => false;
}

/// Health ring with the fixes that raise it.
class HealthArtwork extends StatelessWidget {
  const HealthArtwork({super.key});

  static const _fixes = [
    ('Reused password changed', true),
    ('Weak password replaced', true),
    ('Travel card expires soon', false),
  ];

  @override
  Widget build(BuildContext context) => ArtTile(
    color: const Color(0xFF0B7A5B),
    seed: 4,
    radius: 24,
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: FittedBox(
          child: SizedBox(
            width: 280,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ProgressRing(
                      value: 0.92,
                      size: 128,
                      thickness: 13,
                      color: const Color(0xFF059669),
                      child: Text('92', style: context.text.displaySmall),
                    ),
                    const SizedBox(height: 18),
                    for (final (text, isDone) in _fixes)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          spacing: 10,
                          children: [
                            Icon(
                              isDone
                                  ? Icons.check_circle_rounded
                                  : Icons.event_busy_rounded,
                              color: isDone
                                  ? const Color(0xFF059669)
                                  : const Color(0xFFD97706),
                              size: 22,
                            ),
                            Expanded(
                              child: Text(text, style: context.text.titleSmall),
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
      ),
    ),
  );
}

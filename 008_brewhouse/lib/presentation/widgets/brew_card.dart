import 'package:brewhouse/core/core.dart';

import '../formatting.dart';

/// The prepaid card with a pour-over inspired pattern.
class BrewCard extends StatelessWidget {
  const BrewCard({super.key, required this.balance, required this.holder});

  final int balance;
  final String holder;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(26),
    child: CustomPaint(
      painter: const _RingsPainter(),
      child: Container(
        height: 190,
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Brew card',
                    style: context.text.titleMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                const Icon(Icons.coffee_rounded, color: Color(0xFFE8B873)),
              ],
            ),
            const Spacer(),
            FittedBox(
              child: Text(
                usd(balance),
                style: context.text.displayMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: Gap.xs),
            Text(
              holder,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodyMedium?.copyWith(color: Colors.white70),
            ),
          ],
        ),
      ),
    ),
  );
}

class _RingsPainter extends CustomPainter {
  const _RingsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7A543B), Color(0xFF2E1C14)],
        ).createShader(rect),
    );
    final centre = Offset(size.width * 0.88, size.height * 0.72);
    for (var i = 1; i < 9; i++) {
      canvas.drawCircle(
        centre,
        i * 19,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..color = const Color(0xFFE8B873).withValues(alpha: 0.22 - i * 0.022),
      );
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => false;
}

import 'dart:math' as math;

import 'package:clinicly/core/core.dart';

/// Illustrated street plan with a pin; not a real map.
class ClinicMap extends StatelessWidget {
  const ClinicMap({super.key, required this.seed});

  final int seed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _MapPainter(
              seed: seed,
              land: isDark ? const Color(0xFF20262A) : const Color(0xFFEAEFEC),
              road: isDark ? const Color(0xFF343C42) : Colors.white,
              park: isDark ? const Color(0xFF203A30) : const Color(0xFFCBE6CF),
              block: isDark ? const Color(0xFF2A3136) : const Color(0xFFDDE4E1),
            ),
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: context.colors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: Icon(
                Icons.local_hospital_rounded,
                color: context.colors.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter({
    required this.seed,
    required this.land,
    required this.road,
    required this.park,
    required this.block,
  });

  final int seed;
  final Color land;
  final Color road;
  final Color park;
  final Color block;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    canvas.drawRect(Offset.zero & size, Paint()..color = road);
    var y = -12.0;
    while (y < size.height) {
      final height = 34 + random.nextDouble() * 22;
      var x = -random.nextDouble() * 40;
      while (x < size.width) {
        final width = 40 + random.nextDouble() * 60;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, width, height),
            const Radius.circular(6),
          ),
          Paint()
            ..color = switch (random.nextInt(7)) {
              0 => park,
              1 || 2 => block,
              _ => land,
            },
        );
        x += width + 8;
      }
      y += height + 10;
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.seed != seed || old.land != land;
}

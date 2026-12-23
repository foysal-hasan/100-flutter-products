import 'dart:math' as math;

import 'package:railmate/core/core.dart';

/// Decorative matrix code with a bullseye, stable for the same [data].
class TicketCode extends StatelessWidget {
  const TicketCode({super.key, required this.data, this.size = 180});

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Ticket code',
    child: Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: CustomPaint(painter: _CodePainter(data)),
    ),
  );
}

class _CodePainter extends CustomPainter {
  const _CodePainter(this.data);

  final String data;

  static const _cells = 27;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(
      data.codeUnits.fold<int>(5, (h, c) => (h * 31 + c) & 0x3fffffff),
    );
    final cell = size.width / _cells;
    final paint = Paint()..color = const Color(0xFF14151A);
    const middle = _cells ~/ 2;
    for (var y = 0; y < _cells; y++) {
      for (var x = 0; x < _cells; x++) {
        final ring = math.max((x - middle).abs(), (y - middle).abs());
        final isDark = ring <= 5 ? ring.isEven : random.nextBool();
        if (isDark) {
          canvas.drawRect(
            Rect.fromLTWH(x * cell, y * cell, cell + 0.3, cell + 0.3),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_CodePainter old) => old.data != data;
}

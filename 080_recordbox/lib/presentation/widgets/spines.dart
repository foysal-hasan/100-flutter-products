import 'package:recordbox/core/core.dart';

import '../../domain/record.dart';

/// Record spines standing on a wooden board.
class Spines extends StatelessWidget {
  const Spines({super.key, required this.records, this.height = 96});

  final List<VinylRecord> records;
  final double height;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(double.infinity, height),
    painter: _SpinePainter([for (final r in records) (r.color, r.year)]),
  );
}

class _SpinePainter extends CustomPainter {
  const _SpinePainter(this.spines);

  final List<(int, int)> spines;

  @override
  void paint(Canvas canvas, Size size) {
    final board = size.height * 0.1;
    final floor = size.height - board;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, floor),
      Paint()..color = const Color(0xFF3B2417),
    );
    final width = spines.isEmpty
        ? 0.0
        : ((size.width - 16) / spines.length).clamp(3.0, 20.0);
    for (final (i, (color, year)) in spines.indexed) {
      final top = floor * (0.1 + (year % 5) * 0.012);
      final spine = Rect.fromLTWH(8 + i * width, top, width - 1.2, floor - top);
      canvas
        ..drawRect(spine, Paint()..color = Color(color))
        ..drawRect(
          Rect.fromLTWH(
            spine.left,
            top + (floor - top) * (0.14 + year % 3 * 0.1),
            spine.width,
            floor * 0.24,
          ),
          Paint()..color = const Color(0xCCF6EAD4),
        );
    }
    canvas.drawRect(
      Rect.fromLTWH(0, floor, size.width, board),
      Paint()..color = const Color(0xFF8A5230),
    );
  }

  @override
  bool shouldRepaint(_SpinePainter old) => old.spines != spines;
}

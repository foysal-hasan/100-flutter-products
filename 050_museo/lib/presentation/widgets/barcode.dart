import 'package:museo/core/core.dart';

import '../../domain/visit.dart';

/// Scannable Code 39 barcode, always dark on white.
class Barcode extends StatelessWidget {
  const Barcode(this.text, {super.key, this.height = 84});

  final String text;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Barcode $text',
    child: Container(
      width: double.infinity,
      height: height,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: CustomPaint(painter: _BarcodePainter(code39(text))),
    ),
  );
}

class _BarcodePainter extends CustomPainter {
  const _BarcodePainter(this.elements);

  final List<bool> elements;

  static const _wide = 2.5;

  @override
  void paint(Canvas canvas, Size size) {
    final units = elements.fold<double>(0, (sum, w) => sum + (w ? _wide : 1));
    final unit = size.width / units;
    final paint = Paint()
      ..color = Colors.black
      ..isAntiAlias = false;
    var x = 0.0;
    for (final (i, wide) in elements.indexed) {
      final width = unit * (wide ? _wide : 1);
      if (i.isEven) {
        canvas.drawRect(Rect.fromLTWH(x, 0, width, size.height), paint);
      }
      x += width;
    }
  }

  @override
  bool shouldRepaint(_BarcodePainter old) => old.elements != elements;
}

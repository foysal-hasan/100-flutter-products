import 'package:parcelo/core/core.dart';

import '../../domain/barcode.dart';

/// Scannable Code 39 barcode. Always black on white.
class Barcode extends StatelessWidget {
  const Barcode(this.text, {super.key, this.height = 76});

  final String text;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Barcode $text',
    excludeSemantics: true,
    child: ColoredBox(
      color: Colors.white,
      child: Column(
        children: [
          SizedBox(
            height: height,
            width: double.infinity,
            child: CustomPaint(painter: _BarcodePainter(code39(text))),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            style: context.text.titleSmall?.copyWith(
              color: Colors.black,
              letterSpacing: 2.4,
            ),
          ),
        ],
      ),
    ),
  );
}

class _BarcodePainter extends CustomPainter {
  const _BarcodePainter(this.modules);

  final List<int> modules;

  @override
  void paint(Canvas canvas, Size size) {
    final total = modules.fold(0, (sum, m) => sum + m);
    final unit = size.width / total;
    final paint = Paint()..color = Colors.black;
    var x = 0.0;
    for (final (i, module) in modules.indexed) {
      final width = module * unit;
      if (i.isEven) {
        canvas.drawRect(Rect.fromLTWH(x, 0, width, size.height), paint);
      }
      x += width;
    }
  }

  @override
  bool shouldRepaint(_BarcodePainter old) => old.modules != modules;
}

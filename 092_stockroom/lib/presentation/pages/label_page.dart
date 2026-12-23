import 'package:flutter/services.dart';
import 'package:stockroom/core/core.dart';

import '../../domain/code39.dart';
import '../../domain/product.dart';
import '../widgets/blocks.dart';

/// Printable shelf label with a scannable Code 39 barcode of the SKU.
class LabelPage extends StatelessWidget {
  const LabelPage({super.key, required this.product});

  final Product product;

  static const _ink = Color(0xFF111827);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Shelf label')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: context.colors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      product.name,
                      style: context.text.titleLarge?.copyWith(color: _ink),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    product.bin,
                    style: context.text.displaySmall?.copyWith(
                      color: _ink,
                      height: 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (Code39.canEncode(product.sku)) ...[
                SizedBox(
                  height: 96,
                  child: Semantics(
                    label: 'Barcode ${product.sku}',
                    child: CustomPaint(
                      painter: _BarcodePainter(Code39.encode(product.sku)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Text(
                product.sku,
                textAlign: TextAlign.center,
                style: context.text.titleMedium?.copyWith(
                  color: _ink,
                  letterSpacing: 3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Muted(
          'Code 39, readable by common handheld scanners. Take a screenshot to print it.',
          center: true,
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: product.sku));
            context.toast('SKU copied');
          },
          icon: const Icon(Icons.copy_rounded, size: 18),
          label: const Text('Copy SKU'),
        ),
      ],
    ),
  );
}

class _BarcodePainter extends CustomPainter {
  const _BarcodePainter(this.widths);

  final List<int> widths;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / widths.fold(0, (sum, w) => sum + w);
    final paint = Paint()
      ..color = LabelPage._ink
      ..isAntiAlias = false;
    var x = 0.0;
    for (final (i, width) in widths.indexed) {
      if (i.isEven) {
        canvas.drawRect(Rect.fromLTWH(x, 0, unit * width, size.height), paint);
      }
      x += unit * width;
    }
  }

  @override
  bool shouldRepaint(_BarcodePainter old) => old.widths != widths;
}

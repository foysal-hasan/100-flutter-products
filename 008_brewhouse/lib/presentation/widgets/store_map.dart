import 'package:brewhouse/core/core.dart';

import '../../domain/store.dart';

/// Drawn city map with a tappable pin per store.
class StoreMap extends StatelessWidget {
  const StoreMap({
    super.key,
    required this.stores,
    this.selectedId,
    this.height = 200,
  });

  final List<Store> stores;
  final String? selectedId;
  final double height;

  static const _pin = 40.0;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _CityPainter(
                  Theme.of(context).brightness == Brightness.dark,
                ),
              ),
            ),
            for (final store in stores)
              Positioned(
                left: store.mapX * (constraints.maxWidth - _pin),
                top: store.mapY * (height - _pin),
                child: Tooltip(
                  message: store.name,
                  child: Container(
                    width: _pin,
                    height: _pin,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: store.id == selectedId
                          ? context.colors.primary
                          : context.colors.surfaceContainerLow,
                      border: Border.all(
                        color: context.colors.primary,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.coffee_rounded,
                      size: 20,
                      color: store.id == selectedId
                          ? context.colors.onPrimary
                          : context.colors.primary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _CityPainter extends CustomPainter {
  const _CityPainter(this.dark);

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Paint line(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    final road = dark ? const Color(0xFF3A2F29) : const Color(0xFFFFFDFA);
    canvas
      ..drawRect(
        Offset.zero & size,
        Paint()
          ..color = dark ? const Color(0xFF241C18) : const Color(0xFFEAE1D6),
      )
      ..drawCircle(
        Offset(w * 0.16, h * 0.9),
        h * 0.34,
        Paint()
          ..color = dark ? const Color(0xFF2A3A2A) : const Color(0xFFCBDDB9),
      );
    for (final (x1, y1, x2, y2) in const [
      (0.0, 0.3, 1.0, 0.16),
      (0.0, 0.76, 1.0, 0.92),
      (0.22, 0.0, 0.34, 1.0),
      (0.58, 0.0, 0.62, 1.0),
      (0.86, 0.0, 0.8, 1.0),
      (0.0, 0.52, 1.0, 0.5),
    ]) {
      canvas.drawLine(
        Offset(w * x1, h * y1),
        Offset(w * x2, h * y2),
        line(road, 8),
      );
    }
    for (final (x1, y1, x2, y2) in const [
      (0.1, 0.0, 0.18, 1.0),
      (0.45, 0.0, 0.48, 1.0),
      (0.72, 0.0, 0.7, 1.0),
      (0.0, 0.12, 1.0, 0.02),
      (0.0, 0.64, 1.0, 0.7),
    ]) {
      canvas.drawLine(
        Offset(w * x1, h * y1),
        Offset(w * x2, h * y2),
        line(road, 3.5),
      );
    }
    // The canal.
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.42)
        ..cubicTo(w * 0.3, h * 0.3, w * 0.4, h * 0.85, w * 0.66, h * 0.8)
        ..cubicTo(w * 0.8, h * 0.78, w * 0.9, h * 0.5, w, h * 0.56),
      line(dark ? const Color(0xFF274252) : const Color(0xFFA9CFDF), 13),
    );
  }

  @override
  bool shouldRepaint(_CityPainter old) => old.dark != dark;
}

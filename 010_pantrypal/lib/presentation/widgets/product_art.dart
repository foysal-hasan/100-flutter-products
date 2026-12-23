import 'dart:math' as math;

import 'package:pantrypal/core/core.dart';

part 'packaged_shapes.dart';
part 'fresh_shapes.dart';
part 'meal_shapes.dart';

/// Drawing of a product standing on the bottom edge of its box.
class ProductArt extends StatelessWidget {
  const ProductArt(this.art, {super.key, this.size = 56, this.faded = false});

  final String art;
  final double size;

  /// For products that ran out.
  final bool faded;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: faded ? 0.28 : 1,
    child: CustomPaint(size: Size.square(size), painter: _ProductPainter(art)),
  );
}

/// [ProductArt] on a tinted tile.
class ProductTile extends StatelessWidget {
  const ProductTile(
    this.art, {
    super.key,
    this.size = 56,
    this.color,
    this.faded = false,
  });

  final String art;
  final double size;
  final Color? color;
  final bool faded;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: (color ?? context.colors.primary).withValues(alpha: 0.13),
      borderRadius: BorderRadius.circular(size * 0.27),
    ),
    child: ProductArt(art, size: size * 0.74, faded: faded),
  );
}

class _ProductPainter extends CustomPainter {
  const _ProductPainter(this.art);

  final String art;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);
    final pen = _Pen(canvas);
    switch (art) {
      case 'milk':
        pen.carton(0xFFF4F8FB, 0xFF4C8FD0);
      case 'juice':
        pen.carton(0xFFFFB13D, 0xFFF07F1E);
      case 'pot':
        pen.pot();
      case 'eggs':
        pen.eggs();
      case 'butter':
        pen.butter();
      case 'cheese':
        pen.cheese();
      case 'meat':
        pen.tray(0xFFE88A86, 0xFFD0605E);
      case 'fish':
        pen.tray(0xFFF6A27E, 0xFFFFD3BE);
      case 'bag':
        pen.bag();
      case 'pasta':
        pen.pasta();
      case 'tin':
        pen.tin();
      case 'jar':
        pen.jar();
      case 'frozen':
        pen.frozen();
      case 'pack':
        pen.pack();
      case 'soap':
        pen.soap();
      case 'roll':
        pen.roll();
      case 'bread':
        pen.bread();
      case 'banana':
        pen.bananas();
      case 'apple':
        pen.apple();
      case 'lemon':
        pen.lemons();
      case 'tomato':
        pen.tomatoes();
      case 'carrot':
        pen.carrots();
      case 'leaves':
        pen.leaves();
      case 'onion':
        pen.onion();
      default:
        if (!pen.meal(art)) pen.pack();
    }
  }

  @override
  bool shouldRepaint(_ProductPainter old) => old.art != art;
}

/// Primitive shapes in a 100 by 100 box.
class _Pen {
  const _Pen(this.canvas);

  final Canvas canvas;

  Paint fill(int c) => Paint()..color = Color(c);

  Paint line(int c, double width) => Paint()
    ..color = Color(c)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void box(double x, double y, double w, double h, int c, [double r = 3]) =>
      canvas.drawRRect(
        RRect.fromLTRBR(x, y, x + w, y + h, Radius.circular(r)),
        fill(c),
      );

  void dot(double x, double y, double r, int c) =>
      canvas.drawCircle(Offset(x, y), r, fill(c));

  void oval(double x, double y, double w, double h, int c) =>
      canvas.drawOval(Rect.fromLTWH(x, y, w, h), fill(c));

  void shape(List<(double, double)> points, int c) {
    final path = Path()..moveTo(points.first.$1, points.first.$2);
    for (final (x, y) in points.skip(1)) {
      path.lineTo(x, y);
    }
    canvas.drawPath(path..close(), fill(c));
  }

  void leaf(double x, double y, double angle, double length, int c) {
    canvas
      ..save()
      ..translate(x, y)
      ..rotate(angle)
      ..drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(length * 0.5, -length * 0.42, length, 0)
          ..quadraticBezierTo(length * 0.5, length * 0.42, 0, 0),
        fill(c),
      )
      ..restore();
  }
}

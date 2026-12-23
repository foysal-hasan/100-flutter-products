import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import 'art_canvas.dart';

/// Artwork behind a frame and mat. A null [frame] shows the bare sheet.
class FramedArt extends StatelessWidget {
  const FramedArt({super.key, required this.recipe, required this.frame});

  final ArtRecipe recipe;
  final PrintFrame frame;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 0.85,
    child: LayoutBuilder(
      builder: (context, box) {
        final unit = box.maxWidth;
        final isFramed = frame != PrintFrame.none;
        return DecoratedBox(
          decoration: const BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Color(0x55000000),
                blurRadius: 16,
                offset: Offset(3, 9),
              ),
            ],
          ),
          child: Container(
            color: Color(frame.color),
            padding: EdgeInsets.all(isFramed ? unit * 0.045 : 0),
            child: Container(
              color: const Color(0xFFFCFBF8),
              padding: EdgeInsets.all(isFramed ? unit * 0.07 : 0),
              child: ArtCanvas(recipe),
            ),
          ),
        );
      },
    ),
  );
}

/// The print at true scale above a 200 cm sofa.
class RoomView extends StatelessWidget {
  const RoomView({
    super.key,
    required this.recipe,
    required this.frame,
    required this.size,
  });

  final ArtRecipe recipe;
  final PrintFrame frame;
  final PrintSize size;

  /// Width of the visible wall.
  static const _wallCm = 290.0;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1.08,
    child: ClipRect(
      child: CustomPaint(
        painter: _RoomPainter(),
        child: LayoutBuilder(
          builder: (context, box) {
            final width = size.widthCm / _wallCm * box.maxWidth;
            return Align(
              alignment: const Alignment(0, -0.62),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                width: width,
                height: width / 0.85,
                child: FramedArt(recipe: recipe, frame: frame),
              ),
            );
          },
        ),
      ),
    ),
  );
}

class _RoomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Paint fill(int color) => Paint()..color = Color(color);
    RRect block(double x, double y, double width, double height, double r) =>
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x * w, y * h, width * w, height * h),
          Radius.circular(r * w),
        );
    canvas
      ..drawRect(
        Offset.zero & size,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEDE8DF), Color(0xFFD9D1C3)],
          ).createShader(Offset.zero & size),
      )
      ..drawRect(Rect.fromLTWH(0, h * .87, w, h * .13), fill(0xFFB99B78))
      ..drawRect(Rect.fromLTWH(0, h * .855, w, h * .015), fill(0xFFF7F4EE))
      // Window light.
      ..drawPath(
        Path()
          ..moveTo(0, h * .1)
          ..lineTo(w * .26, h * .28)
          ..lineTo(w * .26, h * .74)
          ..lineTo(0, h * .6)
          ..close(),
        Paint()..color = const Color(0x30FFFFFF),
      )
      // Sofa.
      ..drawRRect(block(.155, .665, .69, .2, .03), fill(0xFF5C6B62))
      ..drawRRect(block(.125, .715, .085, .165, .03), fill(0xFF4F5D55))
      ..drawRRect(block(.79, .715, .085, .165, .03), fill(0xFF4F5D55))
      ..drawRRect(block(.205, .755, .29, .1, .018), fill(0xFF6B7B71))
      ..drawRRect(block(.505, .755, .29, .1, .018), fill(0xFF6B7B71))
      ..drawRRect(block(.225, .69, .11, .085, .012), fill(0xFFE4572E))
      ..drawRRect(block(.18, .88, .02, .035, .003), fill(0xFF3A2C20))
      ..drawRRect(block(.8, .88, .02, .035, .003), fill(0xFF3A2C20))
      // Floor lamp.
      ..drawRect(
        Rect.fromLTWH(w * .925, h * .36, w * .008, h * .54),
        fill(0xFF2B2B2D),
      )
      ..drawPath(
        Path()
          ..moveTo(w * .89, h * .37)
          ..lineTo(w * .905, h * .26)
          ..lineTo(w * .953, h * .26)
          ..lineTo(w * .968, h * .37)
          ..close(),
        fill(0xFFF8EBC9),
      )
      ..drawOval(
        Rect.fromLTWH(w * .89, h * .89, w * .078, h * .025),
        fill(0xFF2B2B2D),
      );
  }

  @override
  bool shouldRepaint(_RoomPainter old) => false;
}

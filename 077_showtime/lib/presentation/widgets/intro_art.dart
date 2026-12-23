import 'package:showtime/core/core.dart';

import 'poster.dart';

/// Three fanned posters.
class IntroArt extends StatelessWidget {
  const IntroArt({super.key, required this.scenes});

  final List<String> scenes;

  static const _colors = {
    'city': Color(0xFF7C3AED),
    'whale': Color(0xFF0284C7),
    'rail': Color(0xFFDC2626),
    'moon': Color(0xFF4338CA),
    'lantern': Color(0xFFB45309),
    'storm': Color(0xFFC2410C),
    'island': Color(0xFF047857),
    'house': Color(0xFF475569),
  };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final height = (box.maxHeight * 0.8).clamp(0.0, box.maxWidth * 0.95);
      final width = height * 0.66;
      return Stack(
        alignment: Alignment.center,
        children: [
          for (final (i, shift, angle) in [
            (1, -.42, -.13),
            (2, .42, .13),
            (0, 0.0, 0.0),
          ])
            Transform.translate(
              offset: Offset(shift * width, shift.abs() * height * 0.1),
              child: Transform.rotate(
                angle: angle,
                child: Container(
                  width: i == 0 ? width : width * 0.88,
                  height: i == 0 ? height : height * 0.88,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x66000000),
                        blurRadius: 24,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: CustomPaint(
                      painter: PosterPainter(_colors[scenes[i]]!, scenes[i]),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// Seat rows under a lit screen with a group of four picked out.
class SeatArt extends StatelessWidget {
  const SeatArt({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _SeatPainter(
      seat: context.colors.primary.withValues(alpha: 0.28),
      picked: context.colors.tertiary,
      light: context.colors.primary,
    ),
  );
}

class _SeatPainter extends CustomPainter {
  const _SeatPainter({
    required this.seat,
    required this.picked,
    required this.light,
  });

  final Color seat;
  final Color picked;
  final Color light;

  @override
  void paint(Canvas canvas, Size size) {
    final beam = Path()
      ..moveTo(size.width * .2, size.height * .1)
      ..lineTo(size.width * .8, size.height * .1)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(
        beam,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [light.withValues(alpha: .5), light.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      )
      ..drawLine(
        Offset(size.width * .18, size.height * .1),
        Offset(size.width * .82, size.height * .1),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round,
      );
    for (var row = 0; row < 6; row++) {
      final scale = .66 + row * .068;
      final cell = size.width * scale / 8;
      final left = (size.width - cell * 8) / 2;
      for (var c = 0; c < 8; c++) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(
              left + c * cell + cell * .1,
              size.height * (.3 + row * .115),
              cell * .8,
              cell * .74,
            ),
            topLeft: Radius.circular(cell * .28),
            topRight: Radius.circular(cell * .28),
            bottomLeft: Radius.circular(cell * .1),
            bottomRight: Radius.circular(cell * .1),
          ),
          Paint()..color = row == 3 && c >= 2 && c < 6 ? picked : seat,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_SeatPainter old) => old.seat != seat;
}

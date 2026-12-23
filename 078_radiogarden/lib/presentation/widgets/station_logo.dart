import 'dart:math' as math;

import 'package:radiogarden/core/core.dart';

import '../../domain/station.dart';

/// Drawn station mark; the motif follows the genre.
class StationLogo extends StatelessWidget {
  const StationLogo({super.key, required this.station, this.size = 52});

  final Station station;
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * 0.26),
    child: CustomPaint(
      size: Size.square(size),
      painter: _LogoPainter(Color(station.color), station.genre),
    ),
  );
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter(this.color, this.genre);

  final Color color;
  final String genre;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width;
    final light = Paint()..color = Colors.white.withValues(alpha: 0.92);
    final soft = Paint()..color = Colors.white.withValues(alpha: 0.35);
    final stroke = Paint()
      ..color = light.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = u * 0.075
      ..strokeCap = StrokeCap.round;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(color, Colors.white, 0.18)!, color],
        ).createShader(Offset.zero & size),
    );
    switch (genre) {
      case 'Jazz' || 'Blues':
        // Record with an off-centre label.
        canvas
          ..drawCircle(Offset(u * .5, u * .5), u * .34, soft)
          ..drawCircle(Offset(u * .5, u * .5), u * .24, stroke)
          ..drawCircle(Offset(u * .5, u * .5), u * .09, light);
      case 'Electronic' || 'Lo-fi':
        for (var i = 0; i < 5; i++) {
          final h = [.3, .58, .42, .66, .24][i] * u;
          canvas.drawLine(
            Offset(u * (.2 + i * .15), (u - h) / 2),
            Offset(u * (.2 + i * .15), (u + h) / 2),
            stroke,
          );
        }
      case 'Ambient' || 'Classical':
        for (var row = 0; row < 3; row++) {
          final path = Path();
          for (var i = 0; i <= 20; i++) {
            final p = Offset(
              u * (.16 + i / 20 * .68),
              u * (.34 + row * .17) + math.sin(i / 20 * math.pi * 2) * u * .06,
            );
            i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
          }
          canvas.drawPath(path, stroke);
        }
      case 'Talk':
        canvas
          ..drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(u * .2, u * .24, u * .6, u * .38),
              Radius.circular(u * .12),
            ),
            light,
          )
          ..drawPath(
            Path()
              ..moveTo(u * .32, u * .58)
              ..lineTo(u * .32, u * .8)
              ..lineTo(u * .54, u * .6)
              ..close(),
            light,
          );
      case 'Latin' || 'Afrobeat' || 'World':
        canvas.drawCircle(Offset(u * .5, u * .5), u * .17, light);
        for (var i = 0; i < 10; i++) {
          final a = i / 10 * math.pi * 2;
          final direction = Offset(math.cos(a), math.sin(a));
          canvas.drawLine(
            Offset(u * .5, u * .5) + direction * u * .26,
            Offset(u * .5, u * .5) + direction * u * .34,
            stroke,
          );
        }
      default:
        for (final r in [.14, .27, .4]) {
          canvas.drawArc(
            Rect.fromCircle(center: Offset(u * .26, u * .74), radius: u * r),
            -math.pi / 2,
            math.pi / 2,
            false,
            stroke,
          );
        }
        canvas.drawCircle(Offset(u * .26, u * .74), u * .06, light);
    }
  }

  @override
  bool shouldRepaint(_LogoPainter old) =>
      old.color != color || old.genre != genre;
}

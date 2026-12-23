import 'package:recordbox/core/core.dart';

import '../../domain/record.dart';
import 'cover_art.dart';

/// Sleeve with the disc peeking out on the right.
class Sleeve extends StatelessWidget {
  const Sleeve({super.key, required this.record, required this.size});

  final VinylRecord record;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size * 1.28,
    height: size,
    child: Stack(
      children: [
        Positioned(
          right: 0,
          top: size * 0.03,
          child: Disc(color: Color(record.color), size: size * 0.94),
        ),
        Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Color(0x55000000),
                blurRadius: 10,
                offset: Offset(2, 4),
              ),
            ],
          ),
          child: RecordCover(record: record),
        ),
      ],
    ),
  );
}

class RecordCover extends StatelessWidget {
  const RecordCover({super.key, required this.record});

  final VinylRecord record;

  @override
  Widget build(BuildContext context) => CoverArt(
    title: record.title,
    artist: record.artist,
    color: record.color,
    year: record.year,
  );
}

class Disc extends StatelessWidget {
  const Disc({super.key, required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: DiscPainter(color));
}

/// Black vinyl with grooves, a light sweep and a coloured label.
class DiscPainter extends CustomPainter {
  const DiscPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF131313));
    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.006
      ..color = Colors.white.withValues(alpha: 0.1);
    for (var i = 0.4; i < 0.97; i += 0.035) {
      canvas.drawCircle(c, r * i, groove);
    }
    final shine = Paint()..color = Colors.white.withValues(alpha: 0.09);
    final edge = Rect.fromCircle(center: c, radius: r * 0.97);
    canvas
      ..drawArc(edge, -1.1, 0.5, true, shine)
      ..drawArc(edge, 2.04, 0.5, true, shine)
      ..drawCircle(c, r * 0.35, Paint()..color = color)
      ..drawCircle(
        c,
        r * 0.27,
        Paint()
          ..color = CoverArt.paper.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.012,
      )
      ..drawRect(
        Rect.fromCenter(
          center: c.translate(0, -r * 0.16),
          width: r * 0.3,
          height: r * 0.035,
        ),
        Paint()..color = CoverArt.paper,
      )
      ..drawRect(
        Rect.fromCenter(
          center: c.translate(0, r * 0.14),
          width: r * 0.2,
          height: r * 0.022,
        ),
        Paint()..color = CoverArt.paper,
      )
      ..drawCircle(c, r * 0.035, Paint()..color = CoverArt.paper);
  }

  @override
  bool shouldRepaint(DiscPainter old) => old.color != color;
}

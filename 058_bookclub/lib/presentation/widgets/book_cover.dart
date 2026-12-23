import 'dart:math' as math;

import 'package:bookclub/core/core.dart';

import '../../domain/book.dart';

const _gold = Color(0xFFF7E7C6);

/// Cloth-bound cover with one of four foil patterns, picked from the title.
class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.book, this.width = 96});

  final Book book;
  final double width;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${book.title} by ${book.author}',
    excludeSemantics: true,
    child: Container(
      width: width,
      height: width * 1.5,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: book.color,
        borderRadius: BorderRadius.horizontal(
          left: const Radius.circular(2),
          right: Radius.circular(width * 0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0x3D000000),
            blurRadius: width * 0.09,
            offset: Offset(width * 0.02, width * 0.04),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _CoverPainter(book.title.codeUnits.fold(0, (a, b) => a + b)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            width * 0.16,
            width * 0.12,
            width * 0.1,
            width * 0.1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  book.title,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleLarge?.copyWith(
                    color: _gold,
                    fontSize: width * 0.142,
                    height: 1.15,
                  ),
                ),
              ),
              Text(
                book.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _gold.withValues(alpha: 0.85),
                  fontSize: width * 0.08,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _CoverPainter extends CustomPainter {
  const _CoverPainter(this.seed);

  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final foil = Paint()
      ..color = _gold.withValues(alpha: 0.34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, w * 0.012);
    final fill = Paint()..color = _gold.withValues(alpha: 0.13);
    final base = Offset(w * 0.58, size.height * 0.64);
    switch (seed % 4) {
      case 0:
        for (var i = 1; i <= 4; i++) {
          canvas.drawCircle(base, w * 0.09 * i, i.isEven ? foil : fill);
        }
      case 1:
        for (var i = 0; i < 6; i++) {
          final y = size.height * (0.5 + i * 0.062);
          canvas.drawPath(
            Path()
              ..moveTo(w * 0.1, y)
              ..quadraticBezierTo(w * 0.33, y - w * 0.12, w * 0.55, y)
              ..quadraticBezierTo(w * 0.78, y + w * 0.12, w, y),
            foil,
          );
        }
      case 2:
        for (var i = 0; i < 3; i++) {
          final r = w * (0.34 - i * 0.1);
          canvas.drawPath(
            Path()
              ..moveTo(base.dx, base.dy - r)
              ..lineTo(base.dx + r, base.dy)
              ..lineTo(base.dx, base.dy + r)
              ..lineTo(base.dx - r, base.dy)
              ..close(),
            i == 1 ? fill : foil,
          );
        }
      default:
        for (var i = 0; i < 12; i++) {
          final angle = i * math.pi / 6;
          final direction = Offset(math.cos(angle), math.sin(angle));
          canvas.drawLine(
            base + direction * w * 0.1,
            base + direction * w * 0.34,
            foil,
          );
        }
        canvas.drawCircle(base, w * 0.07, fill);
    }
    canvas
      ..drawRect(
        Rect.fromLTWH(0, 0, w * 0.07, size.height),
        Paint()..color = Colors.black.withValues(alpha: 0.24),
      )
      ..drawRect(
        Rect.fromLTWH(w * 0.07, 0, w * 0.015, size.height),
        Paint()..color = Colors.white.withValues(alpha: 0.14),
      );
  }

  @override
  bool shouldRepaint(_CoverPainter old) => old.seed != seed;
}

/// Wooden board for books to stand on.
class ShelfBoard extends StatelessWidget {
  const ShelfBoard({super.key});

  @override
  Widget build(BuildContext context) => Container(
    height: 14,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFB4793A), Color(0xFF6F4318)],
      ),
      boxShadow: [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 8,
          offset: Offset(0, 5),
        ),
      ],
    ),
  );
}

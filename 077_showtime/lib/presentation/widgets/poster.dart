import 'dart:math' as math;

import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import 'poster_ink.dart';
import 'poster_scenes.dart';

/// Illustrated film poster. [showTitle] sets the title block for large sizes.
class Poster extends StatelessWidget {
  const Poster({
    super.key,
    required this.movie,
    this.radius = 14,
    this.showTitle = false,
  });

  final Movie movie;
  final double radius;
  final bool showTitle;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${movie.title} poster',
    image: true,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CustomPaint(
        painter: PosterPainter(Color(movie.color), movie.scene),
        child: SizedBox.expand(
          child: showTitle ? _TitleBlock(movie: movie) : null,
        ),
      ),
    ),
  );
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.movie});

  final Movie movie;

  /// Shrinks the title until its longest word fits on one line.
  double _titleSize(double width) {
    final longest = movie.title
        .split(' ')
        .map((w) => w.length)
        .reduce(math.max);
    return math
        .min(width * 0.125, width * 0.84 / (longest * 0.76))
        .clamp(9, 42);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Container(
      alignment: Alignment.bottomLeft,
      padding: EdgeInsets.all(math.max(10, box.maxWidth * 0.07)),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.center,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0xCC000000)],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            movie.title.toUpperCase(),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: context.text.headlineLarge?.copyWith(
              color: Colors.white,
              height: 0.98,
              fontSize: _titleSize(box.maxWidth),
            ),
          ),
          if (box.maxWidth > 180) ...[
            const SizedBox(height: 8),
            Text(
              'A film by ${movie.director}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodySmall?.copyWith(color: Colors.white70),
            ),
          ],
        ],
      ),
    ),
  );
}

class PosterPainter extends CustomPainter {
  const PosterPainter(this.color, this.scene);

  final Color color;
  final String scene;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final ink = PosterInk(color);
    final rect = Offset.zero & size;
    canvas
      ..save()
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [ink.deep, ink.base, ink.glow],
            stops: const [0, 0.55, 1],
          ).createShader(rect),
      );
    paintScene(canvas, size, scene, ink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(PosterPainter old) =>
      old.color != color || old.scene != scene;
}

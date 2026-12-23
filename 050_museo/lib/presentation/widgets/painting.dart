import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import 'painting_painter.dart';

export 'painting_painter.dart';

/// The generated picture of a work. Its composition follows [Artwork.style].
class Painting extends StatelessWidget {
  const Painting(this.work, {super.key});

  final Artwork work;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: '${work.title} by ${work.artist}',
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: PaintingPainter(
          style: work.style,
          color: Color(work.color),
          seed: work.stop,
        ),
      ),
    ),
  );
}

/// A painting inside a frame and mount, as it hangs on the wall.
class FramedPainting extends StatelessWidget {
  const FramedPainting(this.work, {super.key, this.thickness = 8});

  final Artwork work;
  final double thickness;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      boxShadow: [
        BoxShadow(
          color: Color(0x40000000),
          blurRadius: 18,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: Container(
      padding: EdgeInsets.all(thickness * 1.5),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F2E8),
        border: Border.all(color: const Color(0xFF5B4327), width: thickness),
      ),
      child: Painting(work),
    ),
  );
}

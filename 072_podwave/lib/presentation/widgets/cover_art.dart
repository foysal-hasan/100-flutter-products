import 'package:podwave/core/core.dart';

import '../../domain/podcast.dart';
import 'cover_painter.dart';

/// Illustrated show cover. Shows the title once there is room for it.
class ShowArt extends StatelessWidget {
  const ShowArt(this.show, {super.key, this.radius = 18});

  final Show? show;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final show = this.show;
        return CustomPaint(
          painter: CoverPainter(
            motif: show?.motif ?? '',
            color: show == null
                ? context.colors.primary
                : Color(show.colorValue),
          ),
          child: SizedBox.expand(
            child: show == null || width < 110
                ? null
                : Padding(
                    padding: EdgeInsets.all(width * .08),
                    child: Text(
                      show.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.headlineSmall?.copyWith(
                        fontSize: width * .125,
                        height: 1.02,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
          ),
        );
      },
    ),
  );
}

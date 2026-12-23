import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import 'scene_painter.dart';

/// Offline illustration of a story: a duotone scene for its section printed
/// with newspaper halftone dots. The seed varies the composition.
class StoryArt extends StatelessWidget {
  const StoryArt({
    super.key,
    required this.category,
    required this.seed,
    required this.color,
  });

  final NewsCategory category;
  final int seed;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(3),
    child: CustomPaint(
      painter: ScenePainter(category, seed, color),
      child: const SizedBox.expand(),
    ),
  );
}

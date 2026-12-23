import 'package:mindbranch/core/core.dart';

import '../../domain/mind_map.dart';
import '../../domain/outline.dart';
import 'link_painter.dart';

/// A small real map drawn by the app's own painter.
class SampleMapArtwork extends StatelessWidget {
  const SampleMapArtwork({super.key, this.radius = 32});

  final double radius;

  static final MindMap _sample = parseOutline('''
Sunday market
  Stall
    Awning
    [x] Permit
  Menu
    Plum cake
    Iced tea
  Helpers
    Mara
  Music''')!;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          context.colors.primary.withValues(alpha: 0.22),
          context.colors.tertiary.withValues(alpha: 0.18),
        ],
      ),
      borderRadius: BorderRadius.circular(radius),
    ),
    child: CustomPaint(
      painter: MapPreviewPainter(
        _sample,
        withText: true,
        ink: context.text.labelLarge,
      ),
    ),
  );
}

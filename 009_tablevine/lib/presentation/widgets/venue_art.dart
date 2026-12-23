import 'dart:math' as math;

import 'package:tablevine/core/core.dart';

import '../../domain/venue.dart';

part 'venue_brush.dart';
part 'venue_scenes.dart';
part 'venue_scenes_view.dart';

/// Evening scene of a restaurant, tinted with its colour.
class VenueArt extends StatelessWidget {
  const VenueArt(this.venue, {super.key, this.radius = 6, this.child});

  final Venue venue;
  final double radius;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SceneArt(
    scene: venue.scene,
    color: Color(venue.color),
    seed: venue.id.hashCode,
    radius: radius,
    child: child,
  );
}

class SceneArt extends StatelessWidget {
  const SceneArt({
    super.key,
    required this.scene,
    required this.color,
    this.seed = 1,
    this.radius = 6,
    this.child,
  });

  /// One of bistro, arch, counter, harbour or greenhouse.
  final String scene;
  final Color color;
  final int seed;
  final double radius;
  final Widget? child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CustomPaint(
      painter: _ScenePainter(scene, color, seed),
      child: child ?? const SizedBox.expand(),
    ),
  );
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.scene, this.color, this.seed);

  final String scene;
  final Color color;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final brush = _Brush(
      canvas,
      size,
      color,
      focus: scene == 'harbour' ? 0.56 : 0,
    );
    switch (scene) {
      case 'bistro':
        brush.bistro();
      case 'counter':
        brush.counter();
      case 'harbour':
        brush.harbour();
      case 'greenhouse':
        brush.greenhouse(seed);
      default:
        brush.arches();
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.scene != scene || old.color != color || old.seed != seed;
}

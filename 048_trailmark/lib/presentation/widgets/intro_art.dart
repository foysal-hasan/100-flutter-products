import 'dart:math' as math;

import 'package:trailmark/core/core.dart';

import '../../domain/trail.dart';
import 'landscape.dart';
import 'topo_map.dart';

const _sample = Trail(
  id: 'sample',
  name: 'Greycrown',
  region: 'Alder Valley',
  about: '',
  km: 10,
  difficulty: Difficulty.moderate,
  elevation: [200, 320, 380, 560, 900, 760, 480, 300],
  waypoints: [
    Waypoint(km: 2, name: 'Spring', kind: WaypointKind.water),
    Waypoint(km: 5.2, name: 'Top', kind: WaypointKind.view),
    Waypoint(km: 7.8, name: 'Hut', kind: WaypointKind.shelter),
  ],
);

class SummitArtwork extends StatelessWidget {
  const SummitArtwork({super.key});

  @override
  Widget build(BuildContext context) => const Landscape(_sample, radius: 28);
}

class TopoArtwork extends StatelessWidget {
  const TopoArtwork({super.key});

  @override
  Widget build(BuildContext context) =>
      const TopoMap(trail: _sample, km: 6.4, radius: 28);
}

/// Sun arc with a hike that ends before sunset.
class DaylightArtwork extends StatelessWidget {
  const DaylightArtwork({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340, maxHeight: 260),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: SunArcPainter(
                    from: 0.15,
                    to: 0.68,
                    track: context.colors.outlineVariant,
                    walk: context.colors.primary,
                    sun: context.colors.tertiary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Back at 14:10', style: context.text.headlineSmall),
              Text(
                'Two hours before sunset',
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Half circle from sunrise to sunset with the hike marked on it. [from] and
/// [to] are fractions of daylight; values past 1 are after sunset.
class SunArcPainter extends CustomPainter {
  const SunArcPainter({
    required this.from,
    required this.to,
    required this.track,
    required this.walk,
    required this.sun,
  });

  final double from;
  final double to;
  final Color track;
  final Color walk;
  final Color sun;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width / 2 - 12, size.height - 12);
    final center = Offset(size.width / 2, size.height - 4);
    final rect = Rect.fromCircle(center: center, radius: radius);
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..color = color;
    final start = from.clamp(0.0, 1.0);
    final end = to.clamp(0.0, 1.0);
    canvas
      ..drawArc(rect, math.pi, math.pi, false, stroke(track, 10))
      ..drawArc(
        rect,
        math.pi * (1 + start),
        math.pi * math.max(0.01, end - start),
        false,
        stroke(walk, 10),
      )
      ..drawLine(
        Offset(center.dx - radius - 12, center.dy),
        Offset(center.dx + radius + 12, center.dy),
        stroke(track, 2),
      );
    final angle = math.pi * (1 + end);
    final at = center + Offset(math.cos(angle), math.sin(angle)) * radius;
    canvas
      ..drawCircle(at, 15, Paint()..color = sun.withValues(alpha: 0.25))
      ..drawCircle(at, 9, Paint()..color = sun);
  }

  @override
  bool shouldRepaint(SunArcPainter old) =>
      old.from != from || old.to != to || old.track != track;
}

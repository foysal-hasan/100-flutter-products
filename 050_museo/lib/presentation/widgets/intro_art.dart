import 'dart:math' as math;

import 'package:museo/core/core.dart';

import '../../domain/building.dart';
import '../../domain/museum.dart';
import 'barcode.dart';
import 'floor_plan.dart';
import 'painting.dart';

/// Three framed pictures on a gallery wall.
class GalleryArtwork extends StatelessWidget {
  const GalleryArtwork({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: ColoredBox(
      color: const Color(0xFF5E2413),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          final h = math.min(box.maxHeight * 0.72, w * 0.5);
          return Center(
            child: SizedBox(
              height: h,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: w * 0.05,
                children: [
                  for (final (style, color, scale) in const [
                    (ArtStyle.figure, Color(0xFF9F1239), 0.66),
                    (ArtStyle.landscape, Color(0xFFC2410C), 1.0),
                    (ArtStyle.geometry, Color(0xFF0369A1), 0.66),
                  ])
                    Container(
                      width: w * 0.25 * (0.6 + scale * 0.4),
                      height: h * scale,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F2E8),
                        border: Border.all(
                          color: const Color(0xFFC7A468),
                          width: 4,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x59000000),
                            blurRadius: 14,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: CustomPaint(
                        painter: PaintingPainter(
                          style: style,
                          color: color,
                          seed: 5,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}

const _plan = [
  Room(
    id: 'a',
    name: 'Entrance',
    floor: 0,
    kind: RoomKind.hall,
    rect: Rect.fromLTWH(0.34, 0.62, 0.32, 0.38),
    doors: ['b'],
  ),
  Room(
    id: 'b',
    name: 'Room 1',
    floor: 0,
    kind: RoomKind.gallery,
    rect: Rect.fromLTWH(0, 0.46, 0.34, 0.54),
    doors: ['a', 'c'],
  ),
  Room(
    id: 'c',
    name: 'Room 2',
    floor: 0,
    kind: RoomKind.gallery,
    rect: Rect.fromLTWH(0, 0, 0.5, 0.46),
    doors: ['b', 'd'],
  ),
  Room(
    id: 'd',
    name: 'Room 3',
    floor: 0,
    kind: RoomKind.gallery,
    rect: Rect.fromLTWH(0.5, 0, 0.5, 0.62),
    doors: ['c'],
  ),
  Room(
    id: 'e',
    name: 'Cafe',
    floor: 0,
    kind: RoomKind.cafe,
    rect: Rect.fromLTWH(0.66, 0.62, 0.34, 0.38),
    doors: [],
  ),
];

class RouteArtwork extends StatelessWidget {
  const RouteArtwork({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: FloorPlan(
        rooms: _plan,
        selected: 'd',
        route: WalkRoute(_plan.take(4).toList(), 60),
      ),
    ),
  );
}

class TicketArtwork extends StatelessWidget {
  const TicketArtwork({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Entry at', style: context.text.bodyMedium),
              Text('13:30', style: context.text.displayMedium),
              Text('Two adults, one child', style: context.text.bodyLarge),
              const SizedBox(height: 22),
              const Barcode('MU-4K82', height: 70),
            ],
          ),
        ),
      ),
    ),
  );
}

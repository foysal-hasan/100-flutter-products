import 'package:stayza/core/core.dart';

import '../../domain/listing.dart';
import 'room_painter.dart';

enum Room {
  living('Living room'),
  bedroom('Bedroom'),
  kitchen('Kitchen'),
  bath('Bathroom');

  const Room(this.label);

  final String label;

  /// Rooms worth showing for [listing].
  static List<Room> of(Listing listing) => [
    living,
    bedroom,
    if (listing.amenities.contains('Kitchen')) kitchen,
    bath,
  ];
}

/// Illustrated interior in the colours of the listing.
class RoomArt extends StatelessWidget {
  const RoomArt({
    super.key,
    required this.room,
    required this.color,
    this.radius = 0,
  });

  final Room room;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CustomPaint(
      painter: RoomPainter(room, color),
      child: const SizedBox.expand(),
    ),
  );
}

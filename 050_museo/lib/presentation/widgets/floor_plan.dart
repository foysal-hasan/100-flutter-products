import 'package:museo/core/core.dart';

import '../../domain/building.dart';

/// Tappable plan of one floor with an optional walking route.
class FloorPlan extends StatelessWidget {
  const FloorPlan({
    super.key,
    required this.rooms,
    this.selected,
    this.route,
    this.badges = const {},
    this.onSelected,
  });

  final List<Room> rooms;
  final String? selected;
  final WalkRoute? route;

  /// Small text per room id, for example seen counts.
  final Map<String, String> badges;
  final ValueChanged<Room>? onSelected;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1.12,
    child: LayoutBuilder(
      builder: (context, box) => Stack(
        clipBehavior: Clip.none,
        children: [
          for (final room in rooms)
            Positioned.fromRect(
              rect: Rect.fromLTWH(
                room.rect.left * box.maxWidth,
                room.rect.top * box.maxHeight,
                room.rect.width * box.maxWidth,
                room.rect.height * box.maxHeight,
              ),
              child: _RoomTile(
                room: room,
                compact: route != null,
                selected: room.id == selected,
                badge: badges[room.id],
                onTap: onSelected == null ? null : () => onSelected!(room),
              ),
            ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _RoutePainter(
                  rooms: rooms,
                  route: route,
                  wall: context.colors.onSurface,
                  floor: context.colors.surface,
                  line: context.colors.tertiary,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

IconData? _icon(RoomKind kind) => switch (kind) {
  RoomKind.gallery => null,
  RoomKind.hall => Icons.door_front_door_outlined,
  RoomKind.cafe => Icons.local_cafe_outlined,
  RoomKind.shop => Icons.shopping_bag_outlined,
  RoomKind.stairs => Icons.stairs_outlined,
  RoomKind.lift => Icons.elevator_outlined,
  RoomKind.reading => Icons.menu_book_outlined,
};

class _RoomTile extends StatelessWidget {
  const _RoomTile({
    required this.room,
    required this.compact,
    required this.selected,
    required this.badge,
    required this.onTap,
  });

  final Room room;

  /// Keeps the middle of the room free for the route.
  final bool compact;
  final bool selected;
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final gallery = room.kind == RoomKind.gallery;
    final ink = selected ? colors.onPrimary : colors.onSurface;
    final icon = compact ? null : _icon(room.kind);
    return Semantics(
      button: true,
      selected: selected,
      label: room.name,
      child: Material(
        color: selected
            ? colors.primary
            : gallery
            ? colors.surfaceContainerLowest
            : colors.tertiary.withValues(alpha: 0.13),
        child: InkWell(
          key: ValueKey('room_${room.id}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              mainAxisAlignment: compact
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                if (icon != null) Icon(icon, size: 20, color: ink),
                Flexible(
                  child: Text(
                    room.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: gallery
                        ? context.text.titleMedium?.copyWith(
                            color: ink,
                            fontFamily: context.text.titleLarge?.fontFamily,
                          )
                        : context.text.labelSmall?.copyWith(color: ink),
                  ),
                ),
                if (badge != null)
                  Text(
                    badge!,
                    style: context.text.labelSmall?.copyWith(
                      color: selected
                          ? colors.onPrimary
                          : colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Walls with door gaps, then the route on top.
class _RoutePainter extends CustomPainter {
  const _RoutePainter({
    required this.rooms,
    required this.route,
    required this.wall,
    required this.floor,
    required this.line,
  });

  final List<Room> rooms;
  final WalkRoute? route;
  final Color wall;
  final Color floor;
  final Color line;

  /// Middle of the shared wall of two rooms.
  static Offset? _door(Room a, Room b) {
    final shared = a.rect.intersect(b.rect);
    if (shared.width < -0.001 || shared.height < -0.001) return null;
    return shared.center;
  }

  /// Where the route touches a room, below its label.
  static Offset _anchor(Room room) =>
      Offset(room.rect.center.dx, room.rect.top + room.rect.height * 0.64);

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(Offset p) => Offset(p.dx * size.width, p.dy * size.height);
    final walls = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = wall;
    for (final room in rooms) {
      canvas.drawRect(
        Rect.fromPoints(at(room.rect.topLeft), at(room.rect.bottomRight)),
        walls,
      );
    }
    final gap = Paint()
      ..color = floor
      ..strokeWidth = 5;
    for (final room in rooms) {
      for (final other in rooms) {
        if (room.id.compareTo(other.id) >= 0 ||
            !room.doors.contains(other.id)) {
          continue;
        }
        final door = _door(room, other);
        if (door == null) continue;
        final vertical = room.rect.intersect(other.rect).width.abs() < 0.001;
        final reach = vertical ? const Offset(0, 9) : const Offset(9, 0);
        canvas.drawLine(at(door) - reach, at(door) + reach, gap);
      }
    }
    _drawRoute(canvas, at);
  }

  void _drawRoute(Canvas canvas, Offset Function(Offset) at) {
    final here = {for (final r in rooms) r.id};
    final onFloor = route?.rooms.where((r) => here.contains(r.id)).toList();
    if (onFloor == null || onFloor.isEmpty) return;
    final points = <Offset>[at(_anchor(onFloor.first))];
    for (var i = 1; i < onFloor.length; i++) {
      final door = _door(onFloor[i - 1], onFloor[i]);
      if (door != null) points.add(at(door));
      points.add(at(_anchor(onFloor[i])));
    }
    final path = Path()..addPolygon(points, false);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(
        path,
        stroke
          ..color = floor
          ..strokeWidth = 8,
      )
      ..drawPath(
        path,
        stroke
          ..color = line
          ..strokeWidth = 4.5,
      )
      ..drawCircle(points.first, 8, Paint()..color = floor)
      ..drawCircle(points.first, 5.5, Paint()..color = line)
      ..drawCircle(points.last, 11, Paint()..color = floor)
      ..drawCircle(points.last, 8.5, Paint()..color = line)
      ..drawCircle(points.last, 3.5, Paint()..color = floor);
  }

  @override
  bool shouldRepaint(_RoutePainter old) =>
      old.route != route || old.rooms != rooms || old.wall != wall;
}

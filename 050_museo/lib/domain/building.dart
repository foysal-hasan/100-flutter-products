import 'package:museo/core/core.dart';

enum RoomKind { gallery, hall, cafe, shop, stairs, lift, reading }

/// A space on the floor plan. [rect] uses unit coordinates.
class Room extends Entity {
  const Room({
    required this.id,
    required this.name,
    required this.floor,
    required this.kind,
    required this.rect,
    required this.doors,
  });

  @override
  final String id;
  final String name;
  final int floor;
  final RoomKind kind;
  final Rect rect;

  /// Ids of directly connected rooms.
  final List<String> doors;

  @override
  List<Object?> get props => [id, name, floor, kind, rect, doors];
}

class WalkRoute extends Equatable {
  const WalkRoute(this.rooms, this.metres);

  final List<Room> rooms;
  final double metres;

  static const metresPerMinute = 50;

  int get minutes => (metres / metresPerMinute).ceil();
  bool get changesFloor => rooms.map((r) => r.floor).toSet().length > 1;

  /// Short directions such as `Through Salt and Indigo, take the lift`.
  List<String> get steps => [
    for (var i = 1; i < rooms.length; i++)
      if (rooms[i].floor != rooms[i - 1].floor)
        '${rooms[i].kind == RoomKind.lift ? 'Take the lift' : 'Take the stairs'} '
            '${rooms[i].floor > rooms[i - 1].floor ? 'up' : 'down'} to '
            '${floorName(rooms[i].floor).toLowerCase()}'
      else if (i == rooms.length - 1)
        'Arrive at ${rooms[i].name}'
      else if (rooms[i].kind != RoomKind.lift &&
          rooms[i].kind != RoomKind.stairs)
        'Walk through ${rooms[i].name}'
      else
        'Go to the ${rooms[i].kind == RoomKind.lift ? 'lift' : 'stairs'}',
  ];

  @override
  List<Object?> get props => [rooms, metres];
}

String floorName(int floor) => floor == 0 ? 'Ground floor' : 'Upper floor';

/// Finds shortest walks through the building.
class Building {
  Building(Iterable<Room> rooms) : _rooms = {for (final r in rooms) r.id: r};

  final Map<String, Room> _rooms;

  static const _width = 60.0;
  static const _depth = 50.0;

  Room? room(String id) => _rooms[id];

  List<Room> floor(int floor) =>
      _rooms.values.where((r) => r.floor == floor).toList();

  static double _cost(Room a, Room b) {
    if (a.floor != b.floor) return a.kind == RoomKind.lift ? 30 : 20;
    final dx = (a.rect.center.dx - b.rect.center.dx) * _width;
    final dy = (a.rect.center.dy - b.rect.center.dy) * _depth;
    return Offset(dx, dy).distance;
  }

  /// Dijkstra over doors. With [stepFree] stairs are never climbed. Null when
  /// there is no way.
  WalkRoute? route(String from, String to, {bool stepFree = false}) {
    if (!_rooms.containsKey(from) || !_rooms.containsKey(to)) return null;
    final distance = <String, double>{from: 0};
    final previous = <String, String>{};
    final open = {from};
    final done = <String>{};
    while (open.isNotEmpty) {
      final id = open.reduce((a, b) => distance[a]! <= distance[b]! ? a : b);
      if (id == to) break;
      open.remove(id);
      done.add(id);
      final room = _rooms[id]!;
      for (final next in room.doors) {
        final other = _rooms[next];
        if (other == null || done.contains(next)) continue;
        if (stepFree &&
            room.floor != other.floor &&
            room.kind == RoomKind.stairs) {
          continue;
        }
        final total = distance[id]! + _cost(room, other);
        if (total < (distance[next] ?? double.infinity)) {
          distance[next] = total;
          previous[next] = id;
          open.add(next);
        }
      }
    }
    if (!distance.containsKey(to)) return null;
    final path = [to];
    while (path.first != from) {
      path.insert(0, previous[path.first]!);
    }
    return WalkRoute([for (final id in path) _rooms[id]!], distance[to]!);
  }
}

import 'package:museo/core/core.dart';

import 'building.dart';
import 'museum.dart';

/// An ordered walk past several works.
class Tour extends Entity {
  const Tour({
    required this.id,
    required this.title,
    required this.about,
    required this.stops,
    this.mine = false,
  });

  static const minStops = 2;
  static const maxStops = 12;

  @override
  final String id;
  final String title;
  final String about;

  /// Artwork ids in walking order.
  final List<String> stops;

  /// Built by the visitor, so it can be edited.
  final bool mine;

  @override
  List<Object?> get props => [id, title, about, stops, mine];
}

/// Audio plus a minute of looking per work plus the walk between rooms.
int tourMinutes(
  Iterable<Artwork> works,
  Building building, {
  bool stepFree = false,
}) {
  var seconds = 0.0;
  String? previous;
  for (final work in works) {
    seconds += work.audioSeconds + 60;
    if (previous != null && previous != work.roomId) {
      final route = building.route(previous, work.roomId, stepFree: stepFree);
      seconds += (route?.metres ?? 0) / WalkRoute.metresPerMinute * 60;
    }
    previous = work.roomId;
  }
  return (seconds / 60).round();
}

/// Reorders [works] so each next stop is the nearest unvisited room, starting
/// at [from]. Works in one room keep their label order.
List<Artwork> shortestOrder(
  Iterable<Artwork> works,
  Building building, {
  required String from,
  bool stepFree = false,
}) {
  final left = [...works]..sort((a, b) => a.stop.compareTo(b.stop));
  final ordered = <Artwork>[];
  var here = from;
  double metres(Artwork a) =>
      building.route(here, a.roomId, stepFree: stepFree)?.metres ??
      double.infinity;
  while (left.isNotEmpty) {
    final next = left.reduce((a, b) => metres(b) < metres(a) ? b : a);
    left.remove(next);
    ordered.add(next);
    here = next.roomId;
  }
  return ordered;
}

/// A visitor's named selection of works.
class Album extends Entity {
  const Album({required this.id, required this.name, this.works = const []});

  static const savedId = 'saved';

  @override
  final String id;
  final String name;
  final List<String> works;

  bool get isDefault => id == savedId;

  Album toggle(String work) => Album(
    id: id,
    name: name,
    works: works.contains(work)
        ? works.where((w) => w != work).toList()
        : [...works, work],
  );

  @override
  List<Object?> get props => [id, name, works];
}

/// A private note about a work. Shares the artwork's id.
class ArtNote extends Entity {
  const ArtNote({required this.id, required this.text, required this.date});

  @override
  final String id;
  final String text;
  final DateTime date;

  @override
  List<Object?> get props => [id, text, date];
}

/// A stamp in the visitor's passport. Shares the artwork's id.
class SeenWork extends Entity {
  const SeenWork({required this.id, required this.date});

  @override
  final String id;
  final DateTime date;

  @override
  List<Object?> get props => [id, date];
}

/// Seen and total works per room.
Map<String, (int seen, int total)> passport(
  Iterable<Artwork> works,
  Set<String> seen,
) {
  final rooms = <String, (int, int)>{};
  for (final work in works) {
    final (done, total) = rooms[work.roomId] ?? (0, 0);
    rooms[work.roomId] = (done + (seen.contains(work.id) ? 1 : 0), total + 1);
  }
  return rooms;
}

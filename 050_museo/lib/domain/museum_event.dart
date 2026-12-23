import 'package:museo/core/core.dart';

class MuseumEvent extends Entity {
  const MuseumEvent({
    required this.id,
    required this.title,
    required this.kind,
    required this.about,
    required this.host,
    required this.place,
    required this.start,
    required this.minutes,
    required this.capacity,
    required this.booked,
    this.going = false,
  });

  @override
  final String id;
  final String title;
  final String kind;
  final String about;
  final String host;
  final String place;
  final DateTime start;
  final int minutes;
  final int capacity;

  /// Places taken by others.
  final int booked;
  final bool going;

  DateTime get end => start.add(Duration(minutes: minutes));
  int get left => (capacity - booked - (going ? 1 : 0)).clamp(0, capacity);

  bool overlaps(MuseumEvent other) =>
      start.isBefore(other.end) && other.start.isBefore(end);

  /// Explains why the visitor cannot join, or returns null.
  String? joinProblem(Iterable<MuseumEvent> all, DateTime now) {
    if (!now.isBefore(start)) return 'This event has started';
    if (left == 0) return 'All places are taken';
    final clash = all
        .where((e) => e.id != id && e.going && e.overlaps(this))
        .firstOrNull;
    return clash == null ? null : 'You are at "${clash.title}" then';
  }

  MuseumEvent copyWith({required bool going}) => MuseumEvent(
    id: id,
    title: title,
    kind: kind,
    about: about,
    host: host,
    place: place,
    start: start,
    minutes: minutes,
    capacity: capacity,
    booked: booked,
    going: going,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    kind,
    about,
    host,
    place,
    start,
    minutes,
    capacity,
    booked,
    going,
  ];
}

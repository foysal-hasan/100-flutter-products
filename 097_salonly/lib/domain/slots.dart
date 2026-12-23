import 'package:salonly/core/core.dart';

import 'catalogue.dart';
import 'visit.dart';

/// Half-hour starts on [day] when [artist] can take [minutes] of work: inside
/// their shift, clear of lunch, blocks and other visits, and not in the past.
List<DateTime> freeSlots({
  required Artist artist,
  required DateTime day,
  required int minutes,
  required List<Visit> visits,
  required DateTime now,
  List<TimeBlock> blocks = const [],
  String? ignoreVisitId,
}) {
  if (!artist.worksOn(day)) return const [];
  DateTime at(int hour, [int minute = 0]) =>
      DateTime(day.year, day.month, day.day, hour, minute);
  final busy = [
    (at(artist.lunch), at(artist.lunch + 1)),
    for (final v in visits)
      if (v.artistId == artist.id && v.isActive && v.id != ignoreVisitId)
        (v.start, v.end),
    for (final b in blocks)
      if (b.artistId == artist.id) (b.start, b.end),
  ];
  final close = at(artist.closes);
  return [
    for (var i = 0; i < (artist.closes - artist.opens) * 2; i++)
      at(artist.opens, i * 30),
  ].where((start) {
    final end = start.add(Duration(minutes: minutes));
    return start.isAfter(now) &&
        !end.isAfter(close) &&
        !busy.any((b) => start.isBefore(b.$2) && end.isAfter(b.$1));
  }).toList();
}

/// Every free start across [artists], each with the artist who has the fewest
/// minutes booked that day.
Map<DateTime, Artist> anyArtistSlots({
  required List<Artist> artists,
  required DateTime day,
  required int minutes,
  required List<Visit> visits,
  required DateTime now,
  List<TimeBlock> blocks = const [],
}) {
  int load(Artist a) => visits
      .where((v) => v.artistId == a.id && v.isActive && v.start.isSameDay(day))
      .fold(0, (sum, v) => sum + v.minutes);
  final byLoad = [...artists]..sort((a, b) => load(a).compareTo(load(b)));
  final result = <DateTime, Artist>{};
  for (final artist in byLoad) {
    for (final slot in freeSlots(
      artist: artist,
      day: day,
      minutes: minutes,
      visits: visits,
      blocks: blocks,
      now: now,
    )) {
      result.putIfAbsent(slot, () => artist);
    }
  }
  return Map.fromEntries(
    result.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
  );
}

/// Visits a new block would collide with.
List<Visit> blockConflicts(TimeBlock block, List<Visit> visits) => visits
    .where(
      (v) =>
          v.artistId == block.artistId &&
          v.isActive &&
          v.start.isBefore(block.end) &&
          v.end.isAfter(block.start),
    )
    .toList();

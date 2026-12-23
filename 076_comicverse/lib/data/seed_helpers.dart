import 'package:comicverse/core/core.dart';

/// Most recent Wednesday, the weekly release day.
final lastRelease = () {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - (now.weekday - 3) % 7);
}();

/// [weeks] is the distance of the next issue from [lastRelease].
Json seedSeriesRow(
  String id,
  String title, {
  required String writer,
  required String artist,
  required String publisher,
  required String genre,
  required int color,
  required int issues,
  required int cents,
  required int weeks,
  required int cadence,
  required Map<String, String> keys,
  required String synopsis,
  bool pull = false,
}) => {
  'id': id,
  'title': title,
  'writer': writer,
  'artist': artist,
  'publisher': publisher,
  'genre': genre,
  'color': color,
  'issueCount': issues,
  'priceCents': cents,
  'nextRelease': DateTime(
    lastRelease.year,
    lastRelease.month,
    lastRelease.day + weeks * 7,
  ).toIso8601String(),
  'cadenceDays': cadence,
  'keyIssues': keys,
  'synopsis': synopsis,
  'onPullList': pull,
};

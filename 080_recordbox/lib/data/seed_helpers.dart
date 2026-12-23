import 'package:recordbox/core/core.dart';

DateTime seedDate(int daysAgo, [int hour = 20, int minute = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - daysAgo, hour, minute);
}

/// Tracks are written `title|title;title` with sides split by semicolons.
/// Lengths are spread between three and seven minutes.
List<Json> _tracks(String text) => [
  for (final (s, side) in text.split(';').indexed)
    for (final (i, title) in side.split('|').indexed)
      {
        'side': 'ABCD'[s],
        'title': title,
        'seconds': 180 + (title.length * 47 + i * 61 + s * 29) % 245,
      },
];

Json seedRecord(
  String id,
  String title,
  String artist, {
  required String label,
  required String catalogue,
  required String genre,
  required int year,
  required int color,
  required String grades,
  required int mint,
  required int paid,
  required int monthsAgo,
  required String tracks,
  String format = 'lp',
  String? shelf,
  int? cleanedDaysAgo,
  String notes = '',
}) {
  final [media, sleeve] = grades.split(' ');
  return {
    'id': id,
    'title': title,
    'artist': artist,
    'label': label,
    'catalogue': catalogue,
    'genre': genre,
    'year': year,
    'format': format,
    'color': color,
    'media': media,
    'sleeve': sleeve,
    'mintCents': mint,
    'paidCents': paid,
    'acquiredAt': seedDate(monthsAgo * 30 + 2, 12).toIso8601String(),
    'shelfId': shelf,
    'tracks': _tracks(tracks),
    'notes': notes,
    'cleanedAt': cleanedDaysAgo == null
        ? null
        : seedDate(cleanedDaysAgo, 11).toIso8601String(),
  };
}

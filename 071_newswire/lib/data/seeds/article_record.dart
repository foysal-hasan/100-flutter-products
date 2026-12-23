import 'package:newswire/core/core.dart';

/// Builds an article record; [body] paragraphs are separated by blank lines.
Json articleRecord({
  required int id,
  required int hoursAgo,
  required String category,
  required String author,
  required String place,
  required List<String> topics,
  required String headline,
  required String summary,
  required List<String> keyPoints,
  required String body,
  bool saved = false,
  bool breaking = false,
}) => {
  'id': 'a$id',
  'headline': headline,
  'summary': summary,
  'keyPoints': keyPoints,
  'paragraphs': body.trim().split('\n\n'),
  'author': author,
  'place': place,
  'category': category,
  'topics': topics,
  'publishedAt': seedTime(hours: hoursAgo),
  'isSaved': saved,
  'isBreaking': breaking,
};

/// ISO timestamp the given time before launch.
String seedTime({int days = 0, int hours = 0, int minutes = 0}) =>
    DateTime.now()
        .subtract(Duration(days: days, hours: hours, minutes: minutes))
        .toIso8601String();

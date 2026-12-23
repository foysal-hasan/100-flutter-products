import 'package:newswire/core/core.dart';

import 'article.dart';

/// Furthest point reached in one article on one day.
class Reading extends Entity {
  const Reading({
    required this.id,
    required this.articleId,
    required this.at,
    required this.progress,
  });

  factory Reading.today(String articleId, double progress, {DateTime? now}) {
    final at = now ?? DateTime.now();
    return Reading(
      id: '${articleId}_${at.year}-${at.month}-${at.day}',
      articleId: articleId,
      at: at,
      progress: progress,
    );
  }

  @override
  final String id;
  final String articleId;
  final DateTime at;

  /// 0 to 1.
  final double progress;

  @override
  List<Object?> get props => [id, articleId, at, progress];
}

/// Everything derived from the reading history.
class ReadingLog {
  ReadingLog(this.readings, List<Article> articles, {DateTime? now})
    : _now = now ?? DateTime.now(),
      _articles = {for (final a in articles) a.id: a};

  static const finishedAt = 0.9;

  final List<Reading> readings;
  final Map<String, Article> _articles;
  final DateTime _now;

  double progressOf(String articleId) => readings
      .where((r) => r.articleId == articleId)
      .fold(0, (best, r) => r.progress > best ? r.progress : best);

  bool isRead(String articleId) => progressOf(articleId) >= finishedAt;

  /// Started but unfinished articles, latest first.
  List<Article> get unfinished {
    final latest = [...readings]..sort((a, b) => b.at.compareTo(a.at));
    final ids = {
      for (final r in latest)
        if (progressOf(r.articleId) < finishedAt) r.articleId,
    };
    return [for (final id in ids) ?_articles[id]];
  }

  /// Minutes read on [day]. Rereading what was already read adds nothing.
  double minutesOn(DateTime day) {
    final sorted = [...readings]..sort((a, b) => a.at.compareTo(b.at));
    final reached = <String, double>{};
    var minutes = 0.0;
    for (final r in sorted) {
      final before = reached[r.articleId] ?? 0;
      if (r.progress <= before) continue;
      reached[r.articleId] = r.progress;
      if (r.at.isSameDay(day)) {
        final length = _articles[r.articleId]?.readingMinutes ?? 0;
        minutes += length * (r.progress - before);
      }
    }
    return minutes;
  }

  /// The last [count] days ending today, oldest first.
  List<DateTime> lastDays(int count) => [
    for (var i = count - 1; i >= 0; i--)
      DateTime(_now.year, _now.month, _now.day - i),
  ];

  double get minutesThisWeek =>
      lastDays(7).fold(0, (sum, day) => sum + minutesOn(day));

  /// Consecutive days with reading. A streak stays alive until the end of the
  /// day after the last read.
  int get streak {
    final days = {for (final r in readings) r.at.dateOnly};
    var day = _now.dateOnly;
    if (!days.contains(day)) day = DateTime(day.year, day.month, day.day - 1);
    var count = 0;
    while (days.contains(day)) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }

  /// Finished articles per section over the last [days] days.
  Map<NewsCategory, int> sectionMix({int days = 30}) {
    final from = DateTime(_now.year, _now.month, _now.day - days);
    final seen = {
      for (final r in readings)
        if (r.progress >= finishedAt && r.at.isAfter(from)) r.articleId,
    };
    return {
      for (final category in NewsCategory.values)
        category: seen
            .where((id) => _articles[id]?.category == category)
            .length,
    };
  }

  /// Sections nothing was finished in during the last week.
  List<NewsCategory> get blindSpots => [
    for (final MapEntry(:key, :value) in sectionMix(days: 7).entries)
      if (value == 0) key,
  ];
}

import 'article.dart';
import 'follow.dart';

/// Picks the daily briefing: breaking news first, then the newest story of each
/// remaining section, skipping muted topics. Stories older than two days are
/// used only when nothing newer exists.
List<Article> dailyBriefing(
  List<Article> articles,
  Interests interests, {
  required int size,
  required DateTime now,
}) {
  final fresh = edition(articles).where((a) => !interests.isMuted(a)).toList();
  final recent = fresh
      .where((a) => now.difference(a.publishedAt).inHours < 48)
      .toList();
  final pool = recent.isEmpty ? fresh : recent;
  final picks = <Article>[...pool.where((a) => a.isBreaking).take(1)];
  final sections = {for (final a in picks) a.category};
  for (final a in pool) {
    if (picks.length >= size) break;
    if (sections.add(a.category)) picks.add(a);
  }
  for (final a in pool) {
    if (picks.length >= size) break;
    if (!picks.contains(a)) picks.add(a);
  }
  return picks;
}

/// Unread stories that fit into [minutes], filling the time as fully as
/// possible: longest first, then whatever still fits.
List<Article> fitInto(int minutes, List<Article> candidates) {
  final sorted = [...candidates]
    ..sort((a, b) => b.readingMinutes.compareTo(a.readingMinutes));
  final picks = <Article>[];
  var left = minutes;
  for (final a in sorted) {
    if (a.readingMinutes <= left) {
      picks.add(a);
      left -= a.readingMinutes;
    }
  }
  return picks;
}

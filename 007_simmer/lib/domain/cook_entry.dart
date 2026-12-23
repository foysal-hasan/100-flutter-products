import 'package:simmer/core/core.dart' show DateOnly, Entity;

/// One finished cook in the journal.
class CookEntry extends Entity {
  const CookEntry({
    required this.id,
    required this.recipeId,
    required this.title,
    required this.cookedAt,
    required this.servings,
    required this.rating,
    required this.note,
  });

  @override
  final String id;
  final String recipeId;
  final String title;
  final DateTime cookedAt;
  final int servings;

  /// 1 to 5, zero when not rated.
  final int rating;
  final String note;

  @override
  List<Object?> get props => [
    id,
    recipeId,
    title,
    cookedAt,
    servings,
    rating,
    note,
  ];
}

class CookingStats {
  const CookingStats({
    required this.timesCooked,
    required this.weeks,
    required this.weekStreak,
    required this.thisWeek,
    required this.averageRating,
  });

  factory CookingStats.from(
    List<CookEntry> entries,
    DateTime now, {
    int firstWeekday = DateTime.monday,
    int weekCount = 8,
  }) {
    final back = (now.weekday - firstWeekday) % 7;
    DateTime start(int weeksAgo) =>
        DateTime(now.year, now.month, now.day - back - weeksAgo * 7);
    int cookedIn(int weeksAgo) => entries
        .where(
          (e) =>
              !e.cookedAt.isBefore(start(weeksAgo)) &&
              e.cookedAt.isBefore(start(weeksAgo - 1)),
        )
        .length;

    // A week still in progress without a cook does not break the streak.
    var streak = cookedIn(0) > 0 ? 1 : 0;
    for (var week = 1; cookedIn(week) > 0; week++) {
      streak++;
    }
    final counts = <String, int>{};
    for (final e in entries) {
      counts.update(e.recipeId, (n) => n + 1, ifAbsent: () => 1);
    }
    final rated = entries.where((e) => e.rating > 0);
    return CookingStats(
      timesCooked: counts,
      weeks: [for (var w = weekCount - 1; w >= 0; w--) (start(w), cookedIn(w))],
      weekStreak: streak,
      thisWeek: cookedIn(0),
      averageRating: rated.isEmpty
          ? 0
          : rated.fold(0, (sum, e) => sum + e.rating) / rated.length,
    );
  }

  /// Cooks per recipe id.
  final Map<String, int> timesCooked;

  /// Week start and number of cooks, oldest first.
  final List<(DateTime, int)> weeks;
  final int weekStreak;
  final int thisWeek;
  final double averageRating;
}

DateTime? lastCooked(List<CookEntry> entries, String recipeId) {
  final dates = entries
      .where((e) => e.recipeId == recipeId)
      .map((e) => e.cookedAt.dateOnly);
  return dates.isEmpty ? null : dates.reduce((a, b) => a.isAfter(b) ? a : b);
}

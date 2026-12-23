import 'package:trailmark/core/core.dart';

class Review extends Entity {
  const Review({
    required this.id,
    required this.trailId,
    required this.author,
    required this.stars,
    required this.text,
    required this.date,
    this.mine = false,
  });

  @override
  final String id;
  final String trailId;
  final String author;
  final int stars;
  final String text;
  final DateTime date;
  final bool mine;

  @override
  List<Object?> get props => [id, trailId, author, stars, text, date, mine];
}

double averageStars(Iterable<Review> reviews) => reviews.isEmpty
    ? 0
    : reviews.fold<int>(0, (s, r) => s + r.stars) / reviews.length;

/// Reviews need at least one logged hike, and there is one per person.
String? reviewBlocker(
  String trailId,
  Iterable<Review> reviews,
  Iterable<String> hikedTrailIds,
) {
  if (reviews.any((r) => r.trailId == trailId && r.mine)) {
    return 'You already reviewed this trail';
  }
  if (!hikedTrailIds.contains(trailId)) {
    return 'Log this hike first, then review it';
  }
  return null;
}

enum TrailStatus {
  clear('Clear', Color(0xFF16A34A), Icons.check_circle_rounded),
  muddy('Muddy', Color(0xFF92600A), Icons.water_drop_rounded),
  icy('Snow or ice', Color(0xFF0369A1), Icons.ac_unit_rounded),
  blocked('Partly blocked', Color(0xFFD97706), Icons.park_rounded),
  closed('Closed', Color(0xFFDC2626), Icons.block_rounded);

  const TrailStatus(this.label, this.color, this.icon);

  final String label;
  final Color color;
  final IconData icon;
}

/// What a hiker found on the ground.
class ConditionReport extends Entity {
  const ConditionReport({
    required this.id,
    required this.trailId,
    required this.status,
    required this.note,
    required this.author,
    required this.date,
    this.mine = false,
  });

  static const freshness = Duration(days: 14);

  @override
  final String id;
  final String trailId;
  final TrailStatus status;
  final String note;
  final String author;
  final DateTime date;
  final bool mine;

  @override
  List<Object?> get props => [id, trailId, status, note, author, date, mine];
}

/// Latest report for a trail that is at most two weeks old.
ConditionReport? currentCondition(
  Iterable<ConditionReport> reports,
  String trailId,
  DateTime now,
) {
  final fresh =
      reports
          .where(
            (r) =>
                r.trailId == trailId &&
                now.difference(r.date) <= ConditionReport.freshness,
          )
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
  return fresh.firstOrNull;
}

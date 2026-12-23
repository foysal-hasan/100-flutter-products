import 'package:solemate/core/core.dart';

import 'order.dart';
import 'shoe_size.dart';

class Review extends Entity {
  const Review({
    required this.id,
    required this.sneakerId,
    required this.authorId,
    required this.author,
    required this.rating,
    required this.body,
    required this.fit,
    required this.size,
    required this.createdAt,
  });

  static const minLength = 12;

  @override
  final String id;
  final String sneakerId;
  final String authorId;
  final String author;
  final int rating;
  final String body;
  final ShoeFit fit;
  final int size;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    id,
    sneakerId,
    authorId,
    author,
    rating,
    body,
    fit,
    size,
    createdAt,
  ];
}

/// Aggregates of one sneaker's reviews.
class ReviewSummary {
  const ReviewSummary._(this.count, this.average, this.byStars, this.fit);

  factory ReviewSummary.of(Iterable<Review> reviews) {
    final byStars = <int, int>{for (var star = 5; star >= 1; star--) star: 0};
    final byFit = <ShoeFit, int>{};
    var sum = 0;
    for (final review in reviews) {
      sum += review.rating;
      byStars.update(review.rating, (n) => n + 1);
      byFit.update(review.fit, (n) => n + 1, ifAbsent: () => 1);
    }
    final count = reviews.length;
    ShoeFit? fit;
    for (final entry in byFit.entries) {
      if (entry.value * 2 > count) fit = entry.key;
    }
    return ReviewSummary._(
      count,
      count == 0 ? 0 : (sum / count * 10).round() / 10,
      byStars,
      fit,
    );
  }

  final int count;

  /// Rounded to one decimal; zero without reviews.
  final double average;
  final Map<int, int> byStars;

  /// The fit most reviewers report, or null without a majority.
  final ShoeFit? fit;
}

/// The size of [sneakerId] that [orders] delivered, or null when the shopper
/// does not own the pair. Only owners can review.
int? ownedSize(List<Order> orders, String sneakerId, DateTime now) {
  for (final order in orders) {
    if (order.statusAt(now) != OrderStatus.delivered) continue;
    for (final line in order.lines) {
      if (line.productId == sneakerId) return line.size;
    }
  }
  return null;
}

import 'package:stayza/core/core.dart';

class Review extends Entity {
  const Review({
    required this.id,
    required this.listingId,
    required this.author,
    required this.rating,
    required this.text,
    required this.date,
    this.bookingId,
    this.reply = '',
  });

  @override
  final String id;
  final String listingId;
  final String author;

  /// 1 to 5 stars.
  final int rating;
  final String text;
  final DateTime date;

  /// Set on reviews by the signed-in user.
  final String? bookingId;
  final String reply;

  @override
  List<Object?> get props => [
    id, listingId, author, rating, text, date, bookingId, reply, //
  ];
}

/// Aggregate of the reviews of one listing or host.
class RatingSummary extends Equatable {
  const RatingSummary(this.reviews);

  factory RatingSummary.of(String listingId, List<Review> all) =>
      RatingSummary(all.where((r) => r.listingId == listingId).toList());

  final List<Review> reviews;

  int get count => reviews.length;
  double get average => reviews.isEmpty
      ? 0
      : reviews.fold(0, (sum, r) => sum + r.rating) / reviews.length;

  /// `4.8`, or `New` before the first review.
  String get label => reviews.isEmpty ? 'New' : average.toStringAsFixed(1);

  int stars(int rating) => reviews.where((r) => r.rating == rating).length;

  /// Consistently loved: at least four reviews averaging 4.75 or more.
  bool get isFavourite => count >= 4 && average >= 4.75;

  @override
  List<Object?> get props => [reviews];
}

enum ReviewSort { newest, highest, lowest }

List<Review> filterReviews(
  List<Review> all, {
  String query = '',
  int? stars,
  ReviewSort sort = ReviewSort.newest,
}) =>
    all
        .where(
          (r) =>
              (stars == null || r.rating == stars) &&
              r.text.toLowerCase().contains(query.trim().toLowerCase()),
        )
        .toList()
      ..sort((a, b) {
        final byStars = switch (sort) {
          ReviewSort.newest => 0,
          ReviewSort.highest => b.rating.compareTo(a.rating),
          ReviewSort.lowest => a.rating.compareTo(b.rating),
        };
        return byStars != 0 ? byStars : b.date.compareTo(a.date);
      });

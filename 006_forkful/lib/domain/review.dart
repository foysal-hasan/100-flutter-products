import 'package:forkful/core/core.dart' show Entity;

class Review extends Entity {
  const Review({
    required this.id,
    required this.restaurantId,
    required this.author,
    required this.stars,
    required this.comment,
    required this.createdAt,
    this.orderId,
    this.tags = const [],
  });

  static const praise = [
    'Tasty',
    'Generous portions',
    'Well packed',
    'Still hot',
    'Good value',
  ];
  static const complaints = [
    'Arrived cold',
    'Small portions',
    'Spilled',
    'Slow',
    'Overpriced',
  ];

  @override
  final String id;
  final String restaurantId;

  /// Set when written from this account's order.
  final String? orderId;
  final String author;
  final int stars;
  final String comment;
  final List<String> tags;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    id,
    restaurantId,
    orderId,
    author,
    stars,
    comment,
    tags,
    createdAt,
  ];
}

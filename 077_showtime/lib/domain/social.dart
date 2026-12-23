import 'package:showtime/core/core.dart';

class Review extends Entity {
  const Review({
    required this.id,
    required this.movieId,
    required this.author,
    required this.stars,
    required this.text,
    required this.createdAt,
    this.isMine = false,
    this.hasSpoilers = false,
  });

  @override
  final String id;
  final String movieId;
  final String author;
  final int stars;
  final String text;
  final DateTime createdAt;
  final bool isMine;
  final bool hasSpoilers;

  @override
  List<Object?> get props => [id, stars, text, createdAt, hasSpoilers];
}

/// A film saved for later; the id is the film's.
class WatchItem extends Entity {
  const WatchItem({required this.id, required this.addedAt});

  @override
  final String id;
  final DateTime addedAt;

  @override
  List<Object?> get props => [id, addedAt];
}

import 'package:bookclub/core/core.dart';

const genres = [
  'Literary', 'Mystery', 'Sci-fi', 'Fantasy', 'History', //
  'Nature', 'Stories', 'Classics', 'Memoir',
];

class Book extends Entity {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.pages,
    required this.genre,
    required this.color,
    required this.year,
    this.blurb = '',
    this.ratingSum = 0,
    this.ratingCount = 0,
  });

  @override
  final String id;
  final String title;
  final String author;
  final int pages;
  final String genre;
  final Color color;
  final int year;
  final String blurb;

  /// Stars given by other readers.
  final int ratingSum;
  final int ratingCount;

  /// Average including [mine], where zero means not rated.
  double rating([int mine = 0]) {
    final count = ratingCount + (mine > 0 ? 1 : 0);
    return count == 0 ? 0 : (ratingSum + mine) / count;
  }

  @override
  List<Object?> get props => [
    id,
    title,
    author,
    pages,
    genre,
    color,
    year,
    blurb,
    ratingSum,
    ratingCount,
  ];
}

enum ShelfStatus {
  reading('Reading', Icons.auto_stories_rounded),
  want('Want to read', Icons.bookmark_add_rounded),
  finished('Finished', Icons.done_all_rounded),
  dropped('Set aside', Icons.pause_circle_rounded);

  const ShelfStatus(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// The user's own copy of a book: where it stands and what they thought.
class ShelfEntry extends Entity {
  const ShelfEntry({
    required this.bookId,
    required this.status,
    required this.addedAt,
    this.page = 0,
    this.rating = 0,
    this.review = '',
    this.finishedAt,
  });

  final String bookId;
  final ShelfStatus status;
  final DateTime addedAt;
  final int page;

  /// 1 to 5; zero until rated.
  final int rating;
  final String review;
  final DateTime? finishedAt;

  @override
  String get id => bookId;

  ShelfEntry copyWith({
    ShelfStatus? status,
    int? page,
    int? rating,
    String? review,
    DateTime? Function()? finishedAt,
  }) => ShelfEntry(
    bookId: bookId,
    status: status ?? this.status,
    addedAt: addedAt,
    page: page ?? this.page,
    rating: rating ?? this.rating,
    review: review ?? this.review,
    finishedAt: finishedAt == null ? this.finishedAt : finishedAt(),
  );

  @override
  List<Object?> get props => [
    bookId,
    status,
    addedAt,
    page,
    rating,
    review,
    finishedAt,
  ];
}

/// One sitting with a book.
class ReadingSession extends Entity {
  const ReadingSession({
    required this.id,
    required this.bookId,
    required this.fromPage,
    required this.toPage,
    required this.at,
    this.minutes = 0,
  });

  @override
  final String id;
  final String bookId;
  final int fromPage;
  final int toPage;
  final DateTime at;

  /// Zero when the reader only updated the page.
  final int minutes;

  int get pages => toPage - fromPage;

  @override
  List<Object?> get props => [id, bookId, fromPage, toPage, at, minutes];
}

/// A quote or thought kept in the private journal.
class Note extends Entity {
  const Note({
    required this.id,
    required this.bookId,
    required this.text,
    required this.page,
    required this.createdAt,
    this.isQuote = false,
  });

  @override
  final String id;
  final String bookId;
  final String text;
  final int page;
  final DateTime createdAt;
  final bool isQuote;

  @override
  List<Object?> get props => [id, bookId, text, page, createdAt, isQuote];
}

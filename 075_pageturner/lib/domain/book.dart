import 'package:pageturner/core/core.dart';

/// A place in a book that does not depend on font size or screen.
class Locator extends Equatable implements Comparable<Locator> {
  const Locator(this.chapter, this.offset);

  static const start = Locator(0, 0);

  final int chapter;

  /// Characters from the start of the chapter.
  final int offset;

  @override
  int compareTo(Locator other) => chapter == other.chapter
      ? offset.compareTo(other.offset)
      : chapter.compareTo(other.chapter);

  bool operator >(Locator other) => compareTo(other) > 0;

  @override
  List<Object?> get props => [chapter, offset];
}

int countWords(String text) => RegExp(r"[\w'\u2019-]+").allMatches(text).length;

class Chapter extends Equatable {
  const Chapter(this.title, this.text);

  final String title;
  final String text;

  int get words => countWords(text);

  @override
  List<Object?> get props => [title, text];
}

class Book extends Entity {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.genre,
    required this.year,
    required this.blurb,
    required this.colorValue,
    required this.motif,
    required this.chapters,
    this.communityStars = 0,
    this.isInLibrary = false,
    this.stars = 0,
    this.review = '',
  });

  @override
  final String id;
  final String title;
  final String author;
  final String genre;
  final int year;
  final String blurb;
  final int colorValue;

  /// Names the cover illustration.
  final String motif;
  final List<Chapter> chapters;
  final double communityStars;
  final bool isInLibrary;

  /// The reader's own rating, or zero.
  final int stars;
  final String review;

  int get words => chapters.fold(0, (sum, c) => sum + c.words);

  int get length => chapters.fold(0, (sum, c) => sum + c.text.length);

  Locator get end => Locator(chapters.length - 1, chapters.last.text.length);

  /// Share of the text before [at], from 0 to 1.
  double fractionAt(Locator at) {
    var before = at.offset;
    for (final chapter in chapters.take(at.chapter)) {
      before += chapter.text.length;
    }
    return length == 0 ? 0 : (before / length).clamp(0.0, 1.0);
  }

  /// Words after [at], in this chapter or in the whole book.
  int wordsAfter(Locator at, {bool inChapter = false}) {
    final chapter = chapters[at.chapter];
    final here = countWords(
      chapter.text.substring(at.offset.clamp(0, chapter.text.length)),
    );
    return inChapter
        ? here
        : here +
              chapters
                  .skip(at.chapter + 1)
                  .fold<int>(0, (sum, c) => sum + c.words);
  }

  bool matches(String query) => '$title $author $genre'.toLowerCase().contains(
    query.trim().toLowerCase(),
  );

  Book copyWith({bool? isInLibrary, int? stars, String? review}) => Book(
    id: id,
    title: title,
    author: author,
    genre: genre,
    year: year,
    blurb: blurb,
    colorValue: colorValue,
    motif: motif,
    chapters: chapters,
    communityStars: communityStars,
    isInLibrary: isInLibrary ?? this.isInLibrary,
    stars: stars ?? this.stars,
    review: review ?? this.review,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    author,
    genre,
    year,
    blurb,
    colorValue,
    motif,
    chapters,
    communityStars,
    isInLibrary,
    stars,
    review,
  ];
}

/// Named group of books in the library.
class Shelf extends Entity {
  const Shelf({required this.id, required this.name, this.bookIds = const []});

  @override
  final String id;
  final String name;
  final List<String> bookIds;

  Shelf toggled(String bookId) => Shelf(
    id: id,
    name: name,
    bookIds: bookIds.contains(bookId)
        ? bookIds.where((b) => b != bookId).toList()
        : [...bookIds, bookId],
  );

  Shelf renamed(String name) =>
      Shelf(id: id, name: name.trim(), bookIds: bookIds);

  static String? validateName(
    String? value,
    List<Shelf> existing, [
    String? editingId,
  ]) {
    final name = value?.trim().toLowerCase() ?? '';
    if (name.isEmpty) return 'Name the shelf';
    return existing.any(
          (s) => s.id != editingId && s.name.toLowerCase() == name,
        )
        ? 'You already have this shelf'
        : null;
  }

  @override
  List<Object?> get props => [id, name, bookIds];
}

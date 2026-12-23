import 'package:pageturner/core/core.dart';

import 'book.dart';

class Bookmark extends Entity {
  const Bookmark({
    required this.id,
    required this.bookId,
    required this.at,
    required this.createdAt,
  });

  @override
  final String id;
  final String bookId;
  final Locator at;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, bookId, at, createdAt];
}

enum HighlightColor {
  amber('Amber', Color(0xFFF0B63F)),
  green('Green', Color(0xFF6BA86B)),
  blue('Blue', Color(0xFF5E93CC));

  const HighlightColor(this.label, this.color);

  final String label;
  final Color color;
}

/// A marked passage with an optional note.
class Highlight extends Entity {
  const Highlight({
    required this.id,
    required this.bookId,
    required this.chapter,
    required this.start,
    required this.end,
    required this.color,
    required this.createdAt,
    this.note = '',
  });

  @override
  final String id;
  final String bookId;
  final int chapter;

  /// Character range within the chapter; [end] is exclusive.
  final int start;
  final int end;
  final HighlightColor color;
  final String note;
  final DateTime createdAt;

  Locator get at => Locator(chapter, start);

  String quoteFrom(Book book) {
    final text = book.chapters[chapter].text;
    return text.substring(
      start.clamp(0, text.length),
      end.clamp(0, text.length),
    );
  }

  Highlight copyWith({HighlightColor? color, String? note}) => Highlight(
    id: id,
    bookId: bookId,
    chapter: chapter,
    start: start,
    end: end,
    color: color ?? this.color,
    note: note ?? this.note,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [
    id,
    bookId,
    chapter,
    start,
    end,
    color,
    note,
    createdAt,
  ];
}

/// Highlights as Markdown, grouped by book in reading order.
String highlightsToMarkdown(List<Highlight> highlights, List<Book> books) {
  final buffer = StringBuffer('# Reading notes\n');
  for (final book in books) {
    final own = highlights.where((h) => h.bookId == book.id).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    if (own.isEmpty) continue;
    buffer.write('\n## ${book.title}, ${book.author}\n');
    for (final h in own) {
      buffer.write('\n> ${h.quoteFrom(book)}\n');
      if (h.note.isNotEmpty) buffer.write('\n${h.note}\n');
    }
  }
  return buffer.toString();
}

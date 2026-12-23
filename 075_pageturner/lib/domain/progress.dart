import 'package:pageturner/core/core.dart';

import 'book.dart';

enum ReadingStatus {
  unread('Not started'),
  reading('Reading'),
  finished('Finished');

  const ReadingStatus(this.label);

  final String label;
}

/// Where the reader is in one book.
class ReadingProgress extends Entity {
  const ReadingProgress({
    required this.id,
    this.position = Locator.start,
    this.furthest = Locator.start,
    this.lastReadAt,
    this.finishedAt,
  });

  /// The book's id.
  @override
  final String id;

  /// Page to reopen.
  final Locator position;

  /// Furthest point ever reached. Jumping back never lowers it.
  final Locator furthest;
  final DateTime? lastReadAt;
  final DateTime? finishedAt;

  ReadingStatus get status => finishedAt != null
      ? ReadingStatus.finished
      : lastReadAt != null
      ? ReadingStatus.reading
      : ReadingStatus.unread;

  double fraction(Book book) =>
      finishedAt != null ? 1 : book.fractionAt(furthest);

  ReadingProgress movedTo(Locator at, DateTime now) => ReadingProgress(
    id: id,
    position: at,
    furthest: at > furthest ? at : furthest,
    lastReadAt: now,
    finishedAt: finishedAt,
  );

  /// Marks the book as read. The first finish date is kept.
  ReadingProgress finished(Book book, DateTime now) => ReadingProgress(
    id: id,
    position: Locator.start,
    furthest: book.end,
    lastReadAt: now,
    finishedAt: finishedAt ?? now,
  );

  /// Back to the first page, as if never opened.
  ReadingProgress restarted() => ReadingProgress(id: id);

  @override
  List<Object?> get props => [id, position, furthest, lastReadAt, finishedAt];
}

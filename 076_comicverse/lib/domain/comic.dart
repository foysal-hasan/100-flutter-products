import 'package:comicverse/core/core.dart';

/// One issue of a series. [key] is stable and used in storage.
class IssueRef extends Equatable {
  const IssueRef(this.seriesId, this.issue);

  factory IssueRef.parse(String key) {
    final at = key.lastIndexOf('-');
    return IssueRef(key.substring(0, at), int.parse(key.substring(at + 1)));
  }

  final String seriesId;
  final int issue;

  String get key => '$seriesId-$issue';

  @override
  List<Object?> get props => [seriesId, issue];
}

class Series extends Entity {
  const Series({
    required this.id,
    required this.title,
    required this.writer,
    required this.artist,
    required this.publisher,
    required this.genre,
    required this.synopsis,
    required this.color,
    required this.issueCount,
    required this.priceCents,
    required this.nextRelease,
    required this.cadenceDays,
    required this.keyIssues,
    required this.onPullList,
  });

  @override
  final String id;
  final String title;
  final String writer;
  final String artist;
  final String publisher;
  final String genre;
  final String synopsis;
  final int color;

  /// Issues published before [nextRelease].
  final int issueCount;
  final int priceCents;
  final DateTime nextRelease;
  final int cadenceDays;

  /// Issue number to the reason collectors want it.
  final Map<int, String> keyIssues;
  final bool onPullList;

  /// Published issues on [now], including any that came out since the
  /// catalogue was last refreshed.
  int issuesOut(DateTime now) {
    final days = _days(nextRelease, now);
    return days < 0 ? issueCount : issueCount + 1 + days ~/ cadenceDays;
  }

  /// Publication date of [issue]; later issues follow the series cadence.
  DateTime releaseDate(int issue) => DateTime(
    nextRelease.year,
    nextRelease.month,
    nextRelease.day + (issue - issueCount - 1) * cadenceDays,
  );

  /// Cover art seed, stable across platforms and launches.
  int get artSeed => id.codeUnits.fold(7, (h, c) => (h * 31 + c) % 9973);

  Series copyWith({bool? onPullList}) => Series(
    id: id,
    title: title,
    writer: writer,
    artist: artist,
    publisher: publisher,
    genre: genre,
    synopsis: synopsis,
    color: color,
    issueCount: issueCount,
    priceCents: priceCents,
    nextRelease: nextRelease,
    cadenceDays: cadenceDays,
    keyIssues: keyIssues,
    onPullList: onPullList ?? this.onPullList,
  );

  @override
  List<Object?> get props => [id, title, issueCount, nextRelease, onPullList];
}

/// Whole calendar days from [from] to [to], unaffected by daylight saving.
int _days(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// Where the reader is in one issue, and what they thought of it.
class ReadingRecord extends Entity {
  const ReadingRecord({
    required this.ref,
    required this.page,
    required this.updatedAt,
    this.finishedAt,
    this.rating = 0,
    this.note = '',
  });

  final IssueRef ref;
  final int page;
  final DateTime updatedAt;
  final DateTime? finishedAt;

  /// One to five, or zero when unrated.
  final int rating;
  final String note;

  @override
  String get id => ref.key;

  bool get isFinished => finishedAt != null;

  ReadingRecord turnTo(int page, DateTime now) => ReadingRecord(
    ref: ref,
    page: page,
    updatedAt: now,
    finishedAt: finishedAt ?? (page >= pagesPerIssue - 1 ? now : null),
    rating: rating,
    note: note,
  );

  ReadingRecord review(int rating, String note) => ReadingRecord(
    ref: ref,
    page: page,
    updatedAt: updatedAt,
    finishedAt: finishedAt,
    rating: rating,
    note: note.trim(),
  );

  @override
  List<Object?> get props => [ref, page, updatedAt, finishedAt, rating, note];
}

const pagesPerIssue = 6;

/// An ordered selection of issues across series.
class ReadingList extends Entity {
  const ReadingList({
    required this.id,
    required this.name,
    required this.description,
    required this.issues,
  });

  @override
  final String id;
  final String name;
  final String description;
  final List<IssueRef> issues;

  ReadingList copyWith({
    String? name,
    String? description,
    List<IssueRef>? issues,
  }) => ReadingList(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    issues: issues ?? this.issues,
  );

  /// Appends [ref], or removes it when already listed.
  ReadingList toggle(IssueRef ref) => copyWith(
    issues: issues.contains(ref)
        ? issues.where((r) => r != ref).toList()
        : [...issues, ref],
  );

  /// Moves an issue; [to] is its index after removal from [from].
  ReadingList move(int from, int to) {
    final next = [...issues];
    next.insert(to, next.removeAt(from));
    return copyWith(issues: next);
  }

  @override
  List<Object?> get props => [id, name, description, issues];
}

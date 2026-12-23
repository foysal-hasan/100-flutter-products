import 'comic.dart';
import 'longbox.dart';
import 'pulls.dart';

export 'comic.dart';
export 'longbox.dart';
export 'pulls.dart';

/// Read-only view joining every collection, with the questions screens ask.
class Library {
  Library({
    required this.series,
    this.copies = const [],
    this.records = const [],
    this.boxes = const [],
    this.lists = const [],
    this.orders = const [],
  });

  final List<Series> series;
  final List<Copy> copies;
  final List<ReadingRecord> records;
  final List<StorageBox> boxes;
  final List<ReadingList> lists;
  final List<PullOrder> orders;

  late final Map<String, Series> _seriesById = {
    for (final s in series) s.id: s,
  };
  late final Map<String, ReadingRecord> _recordById = {
    for (final r in records) r.id: r,
  };

  Series? seriesOf(String id) => _seriesById[id];

  ReadingRecord? recordOf(IssueRef ref) => _recordById[ref.key];

  StorageBox? boxOf(String? id) => boxes.where((b) => b.id == id).firstOrNull;

  bool isRead(IssueRef ref) => recordOf(ref)?.isFinished ?? false;

  List<Copy> copiesOf(IssueRef ref) =>
      copies.where((c) => c.ref == ref).toList();

  Set<int> ownedIssues(String seriesId) => {
    for (final copy in copies)
      if (copy.ref.seriesId == seriesId) copy.ref.issue,
  };

  /// Issues in a started run that the user does not own, oldest first.
  List<int> missingIssues(Series series, DateTime now) {
    final owned = ownedIssues(series.id);
    if (owned.isEmpty) return const [];
    return [
      for (var i = 1; i <= series.issuesOut(now); i++)
        if (!owned.contains(i)) i,
    ];
  }

  int valueOf(Copy copy) {
    final series = seriesOf(copy.ref.seriesId);
    return series == null
        ? 0
        : guideValueCents(
            series,
            copy.ref.issue,
            copy.grade,
            variant: copy.variant,
            isSigned: copy.isSigned,
          );
  }

  int totalValue(Iterable<Copy> copies) =>
      copies.fold(0, (sum, copy) => sum + valueOf(copy));

  int inBox(String boxId) => copies.where((c) => c.boxId == boxId).length;

  bool isBoxFull(StorageBox box) => inBox(box.id) >= box.capacity;

  /// Started but unfinished issues, most recent first.
  List<ReadingRecord> get inProgress =>
      records.where((r) => !r.isFinished && _known(r.ref)).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  /// Finished issues, most recent first.
  List<ReadingRecord> get history =>
      records.where((r) => r.isFinished && _known(r.ref)).toList()
        ..sort((a, b) => b.finishedAt!.compareTo(a.finishedAt!));

  bool _known(IssueRef ref) => _seriesById.containsKey(ref.seriesId);

  /// First unread issue of [series], or null when caught up.
  int? nextUnread(Series series, DateTime now) {
    for (var i = 1; i <= series.issuesOut(now); i++) {
      if (!isRead(IssueRef(series.id, i))) return i;
    }
    return null;
  }

  /// First unread published issue of [list].
  IssueRef? nextInList(ReadingList list, DateTime now) => list.issues
      .where((ref) => !isRead(ref) && isPublished(ref, now))
      .firstOrNull;

  bool isPublished(IssueRef ref, DateTime now) =>
      ref.issue <= (seriesOf(ref.seriesId)?.issuesOut(now) ?? 0);

  int readInList(ReadingList list) => list.issues.where(isRead).length;

  /// Published pull-list issues from the last six weeks without a decision.
  List<Release> waitingAtShop(DateTime now) => releasesBetween(
    series,
    orders,
    DateTime(now.year, now.month, now.day - 42),
    DateTime(now.year, now.month, now.day + 1),
  ).where((r) => r.order == null).toList();

  /// Average of the ratings given to a series, or null when none.
  double? ratingOf(String seriesId) {
    final rated = records
        .where((r) => r.ref.seriesId == seriesId && r.rating > 0)
        .toList();
    if (rated.isEmpty) return null;
    return rated.fold<int>(0, (sum, r) => sum + r.rating) / rated.length;
  }

  /// Issues finished in each of the last [weeks] weeks, oldest first.
  List<int> readPerWeek(int weeks, DateTime now) {
    final current = weekStart(now);
    return [
      for (var back = weeks - 1; back >= 0; back--)
        history.where((r) {
          final start = DateTime(
            current.year,
            current.month,
            current.day - back * 7,
          );
          return weekStart(r.finishedAt!) == start;
        }).length,
    ];
  }

  Map<String, int> get readByGenre {
    final counts = <String, int>{};
    for (final r in history) {
      counts.update(
        seriesOf(r.ref.seriesId)!.genre,
        (n) => n + 1,
        ifAbsent: () => 1,
      );
    }
    return Map.fromEntries(
      counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
  }
}

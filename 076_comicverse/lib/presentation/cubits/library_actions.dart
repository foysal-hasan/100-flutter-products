import 'package:comicverse/core/core.dart';

import '../../domain/library.dart';

/// Changes that touch more than one collection. Holds cubits rather than a
/// context, so undo still works after the page that offered it has closed.
class LibraryActions {
  LibraryActions.of(BuildContext context)
    : _series = context.read(),
      _copies = context.read(),
      _records = context.read(),
      _orders = context.read(),
      _lists = context.read();

  final CollectionCubit<Series> _series;
  final CollectionCubit<Copy> _copies;
  final CollectionCubit<ReadingRecord> _records;
  final CollectionCubit<PullOrder> _orders;
  final CollectionCubit<ReadingList> _lists;

  void togglePull(Series series) =>
      _series.update(series.copyWith(onPullList: !series.onPullList));

  /// Collects [release] from the shop and files a copy in the longbox.
  void pickUp(Release release, Grade grade) {
    final copy = Copy(
      id: newId(),
      ref: release.ref,
      grade: grade,
      paidCents: release.series.priceCents,
      acquired: DateTime.now(),
    );
    _copies.add(copy);
    _orders.add(
      PullOrder(
        ref: release.ref,
        isPickedUp: true,
        resolvedAt: DateTime.now(),
        copyId: copy.id,
      ),
    );
  }

  void skip(Release release) => _orders.add(
    PullOrder(ref: release.ref, isPickedUp: false, resolvedAt: DateTime.now()),
  );

  /// Reopens a decision and takes back the copy it created.
  void reopen(IssueRef ref) {
    final order = _orders.byId(ref.key);
    if (order == null) return;
    _orders.remove(order.id);
    final copyId = order.copyId;
    if (copyId != null && _copies.byId(copyId) != null) _copies.remove(copyId);
  }

  void addCopy(Copy copy) => _copies.add(copy);

  void updateCopy(Copy copy) => _copies.update(copy);

  void removeCopy(Copy copy) => _copies.remove(copy.id);

  void turnTo(IssueRef ref, int page) {
    final now = DateTime.now();
    final current = _records.byId(ref.key);
    if (current == null) {
      _records.add(
        ReadingRecord(ref: ref, page: 0, updatedAt: now).turnTo(page, now),
      );
    } else {
      _records.update(current.turnTo(page, now));
    }
  }

  void markRead(IssueRef ref) => turnTo(ref, pagesPerIssue - 1);

  void markUnread(IssueRef ref) => _records.remove(ref.key);

  void restoreRecord(ReadingRecord record) => _records.add(record);

  void review(IssueRef ref, int rating, String note) {
    final record = _records.byId(ref.key);
    if (record != null) _records.update(record.review(rating, note));
  }

  void toggleInList(ReadingList list, IssueRef ref) =>
      _lists.update(list.toggle(ref));
}

extension UndoContext on BuildContext {
  /// Snack bar with an Undo action.
  void undoable(String message, VoidCallback undo) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );
}

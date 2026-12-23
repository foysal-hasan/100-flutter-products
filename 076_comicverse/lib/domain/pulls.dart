import 'package:comicverse/core/core.dart';

import 'comic.dart';

enum PullStatus {
  upcoming('Preordered'),
  ready('Ready at shop'),
  pickedUp('Picked up'),
  skipped('Skipped');

  const PullStatus(this.label);

  final String label;
}

/// What the user decided about one released issue.
class PullOrder extends Entity {
  const PullOrder({
    required this.ref,
    required this.isPickedUp,
    required this.resolvedAt,
    this.copyId,
  });

  final IssueRef ref;
  final bool isPickedUp;
  final DateTime resolvedAt;

  /// Copy added to the longbox on pickup.
  final String? copyId;

  @override
  String get id => ref.key;

  @override
  List<Object?> get props => [ref, isPickedUp, resolvedAt, copyId];
}

/// An issue of a subscribed series due on a given Wednesday.
class Release extends Equatable {
  const Release(this.series, this.issue, this.date, this.order);

  final Series series;
  final int issue;
  final DateTime date;
  final PullOrder? order;

  IssueRef get ref => IssueRef(series.id, issue);

  PullStatus statusAt(DateTime now) {
    final order = this.order;
    if (order != null) {
      return order.isPickedUp ? PullStatus.pickedUp : PullStatus.skipped;
    }
    return date.isAfter(now.dateOnly) ? PullStatus.upcoming : PullStatus.ready;
  }

  @override
  List<Object?> get props => [series, issue, date, order];
}

/// Monday of the week containing [day].
DateTime weekStart(DateTime day) =>
    DateTime(day.year, day.month, day.day - day.weekday + 1);

/// Issues of pull-list series published from [from] up to but excluding [to].
/// A picked-up or skipped issue stays listed after unsubscribing.
List<Release> releasesBetween(
  List<Series> all,
  List<PullOrder> orders,
  DateTime from,
  DateTime to,
) {
  final byRef = {for (final order in orders) order.ref: order};
  return [
    for (final series in all)
      for (
        var issue = 1;
        series.releaseDate(issue).isBefore(to) && issue < 1000;
        issue++
      )
        if (!series.releaseDate(issue).isBefore(from) &&
            (series.onPullList ||
                byRef.containsKey(IssueRef(series.id, issue))))
          Release(
            series,
            issue,
            series.releaseDate(issue),
            byRef[IssueRef(series.id, issue)],
          ),
  ]..sort((a, b) {
    final byDate = a.date.compareTo(b.date);
    return byDate != 0 ? byDate : a.series.title.compareTo(b.series.title);
  });
}

/// Cover price of every release in the month of [day] that was not skipped.
int monthlySpendCents(List<Series> all, List<PullOrder> orders, DateTime day) =>
    releasesBetween(
          all,
          orders,
          DateTime(day.year, day.month),
          DateTime(day.year, day.month + 1),
        )
        .where((r) => r.order == null || r.order!.isPickedUp)
        .fold(0, (sum, r) => sum + r.series.priceCents);

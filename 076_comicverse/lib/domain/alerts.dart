import 'package:comicverse/core/core.dart';

import 'library.dart';

enum AlertKind { release, overdue, budget, box, list }

/// Something worth the reader's attention, derived from their library.
class Alert extends Equatable {
  const Alert({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    this.targetId,
  });

  /// Changes when the situation changes, so a dismissal only hides this event.
  final String id;
  final AlertKind kind;
  final String title;
  final String body;

  /// Box, list or issue key the alert opens.
  final String? targetId;

  @override
  List<Object?> get props => [id, kind, title, body, targetId];
}

/// Days after which an uncollected issue may be returned to the distributor.
const holdDays = 14;

List<Alert> alertsFor(
  Library library, {
  required DateTime now,
  required int budgetCents,
  Set<String> dismissed = const {},
}) {
  final today = now.dateOnly;
  final spend = monthlySpendCents(library.series, library.orders, now);
  return [
    for (final r in library.waitingAtShop(now))
      if (r.date.isBefore(
        DateTime(today.year, today.month, today.day - holdDays),
      ))
        Alert(
          id: 'overdue-${r.ref.key}',
          kind: AlertKind.overdue,
          title: '${r.series.title} #${r.issue} is still on hold',
          body:
              'It came out on ${Fmt.dayMonth(r.date)}. Shops usually hold for '
              '$holdDays days.',
          targetId: r.ref.key,
        )
      else
        Alert(
          id: 'release-${r.ref.key}',
          kind: AlertKind.release,
          title: '${r.series.title} #${r.issue} is out',
          body: 'Waiting at your shop since ${Fmt.weekday(r.date)}.',
          targetId: r.ref.key,
        ),
    if (budgetCents > 0 && spend > budgetCents)
      Alert(
        id: 'budget-${now.year}-${now.month}-$spend',
        kind: AlertKind.budget,
        title: 'Pull list is over budget',
        body:
            '${Fmt.money(spend / 100)} planned this month against '
            '${Fmt.money(budgetCents / 100)}. Skip an issue to catch up.',
      ),
    for (final box in library.boxes)
      if (library.inBox(box.id) * 10 >= box.capacity * 9)
        Alert(
          id: 'box-${box.id}-${library.inBox(box.id)}',
          kind: AlertKind.box,
          title: library.isBoxFull(box)
              ? '${box.name} is full'
              : '${box.name} is almost full',
          body: '${library.inBox(box.id)} of ${box.capacity} slots used.',
          targetId: box.id,
        ),
    for (final list in library.lists)
      if (list.issues.isNotEmpty &&
          library.readInList(list) == list.issues.length)
        Alert(
          id: 'list-${list.id}-${list.issues.length}',
          kind: AlertKind.list,
          title: 'You finished ${list.name}',
          body: 'All ${list.issues.length} issues read. Nice run.',
          targetId: list.id,
        ),
  ].where((alert) => !dismissed.contains(alert.id)).toList();
}

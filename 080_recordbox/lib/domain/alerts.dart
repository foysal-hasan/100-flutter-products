import 'package:recordbox/core/core.dart';

import 'crate.dart';

enum AlertKind { match, loan, clean, stylus, shelf }

class Alert extends Equatable {
  const Alert({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    this.targetId,
    this.isUrgent = false,
  });

  final String id;
  final AlertKind kind;
  final String title;
  final String body;

  /// Want, record or shelf the alert opens.
  final String? targetId;
  final bool isUrgent;

  @override
  List<Object?> get props => [id, kind, title, body, targetId, isUrgent];
}

/// Things to act on: copies within budget, loans due within three days or late,
/// dirty records, a worn stylus and full shelves.
List<Alert> alertsFor(
  Crate crate, {
  required DateTime now,
  required int cleanEvery,
  required String Function(int cents) money,
  Set<String> dismissed = const {},
}) => [
  for (final loan in crate.loans)
    if (loan.isOut && loan.daysLate(now) >= -3)
      if (crate.record(loan.recordId) case final record?)
        Alert(
          id: 'loan-${loan.id}-${loan.isOverdue(now)}',
          kind: AlertKind.loan,
          title: loan.isOverdue(now)
              ? '${loan.borrower} is late with ${record.title}'
              : '${record.title} is due back',
          body: loan.isOverdue(now)
              ? 'Due ${Fmt.weekday(loan.dueAt)}, ${loan.daysLate(now)} days ago.'
              : '${loan.borrower} should return it by '
                    '${Fmt.weekday(loan.dueAt)}.',
          targetId: record.id,
          isUrgent: loan.isOverdue(now),
        ),
  for (final want in crate.wants)
    if (crate.matchesFor(want).firstOrNull case final best?)
      Alert(
        id: 'match-${want.id}-${best.id}',
        kind: AlertKind.match,
        title: '${want.title} for ${money(best.totalCents)}',
        body:
            '${best.seller} has a ${best.media.code} copy, within your '
            '${money(want.maxCents)} limit.',
        targetId: want.id,
      ),
  if (crate.stylus case final stylus?)
    if (stylus.wear(crate.spins) >= 0.9)
      Alert(
        id: 'stylus-${stylus.id}-${stylus.wear(crate.spins) >= 1}',
        kind: AlertKind.stylus,
        title: stylus.wear(crate.spins) >= 1
            ? 'Replace your stylus'
            : 'Your stylus is nearly worn',
        body:
            '${stylus.name} has played ${stylus.hoursUsed(crate.spins).round()} '
            'of ${stylus.lifeHours} hours.',
        isUrgent: stylus.wear(crate.spins) >= 1,
      ),
  for (final record in crate.records)
    if (crate.needsCleaning(record, cleanEvery) && crate.isHome(record.id))
      Alert(
        id: 'clean-${record.id}-${crate.spinsSinceCleaning(record)}',
        kind: AlertKind.clean,
        title: '${record.title} could use a clean',
        body: '${crate.spinsSinceCleaning(record)} spins since the last one.',
        targetId: record.id,
      ),
  for (final shelf in crate.shelves)
    if (crate.isShelfFull(shelf))
      Alert(
        id: 'shelf-${shelf.id}-${shelf.capacity}',
        kind: AlertKind.shelf,
        title: '${shelf.name} is full',
        body: 'All ${shelf.capacity} slots are taken.',
        targetId: shelf.id,
      ),
].where((alert) => !dismissed.contains(alert.id)).toList();

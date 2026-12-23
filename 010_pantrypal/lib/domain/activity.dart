import 'package:pantrypal/core/core.dart' show Equatable;

import 'insights.dart';
import 'pantry_item.dart';

enum ActivityKind { expired, today, soon, low, budget }

/// An inbox entry computed from stock and budget.
class Activity extends Equatable {
  const Activity({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    this.itemId,
  });

  final String id;
  final ActivityKind kind;
  final String title;
  final String body;
  final String? itemId;

  @override
  List<Object?> get props => [id, kind, title, body, itemId];
}

/// Most urgent first. Ids contain the date they refer to, so a new batch
/// produces a new notification.
List<Activity> buildActivity({
  required Iterable<PantryItem> items,
  required BudgetStatus budget,
  required int soonDays,
  required DateTime now,
}) {
  final entries = <Activity>[];
  for (final i in items) {
    final next = i.nextExpiry;
    if (next == null) continue;
    final days = daysUntil(next, now);
    if (days > soonDays) continue;
    final (kind, title) = switch (days) {
      < 0 => (ActivityKind.expired, '${i.name} has expired'),
      0 => (ActivityKind.today, 'Last day for ${i.name.toLowerCase()}'),
      1 => (ActivityKind.soon, '${i.name} until tomorrow'),
      _ => (ActivityKind.soon, '${i.name} for $days more days'),
    };
    entries.add(
      Activity(
        id: '${kind.name}-${i.id}-${next.toIso8601String()}',
        kind: kind,
        title: title,
        body: days < 0
            ? 'Check it, then use it up or throw it away.'
            : 'Plan it into a meal, or freeze it.',
        itemId: i.id,
      ),
    );
  }
  for (final i in items) {
    if (!i.isLow) continue;
    entries.add(
      Activity(
        id: 'low-${i.id}-${i.quantity}',
        kind: ActivityKind.low,
        title: i.quantity == 0
            ? 'Out of ${i.name.toLowerCase()}'
            : '${i.name} is running low',
        body: '${i.restockAmount} ${i.unit} on the shopping list.',
        itemId: i.id,
      ),
    );
  }
  if (budget.budget > 0 && budget.ratio >= 0.9) {
    entries.add(
      Activity(
        id: 'budget-${now.year}-${now.month}-${budget.isOver}',
        kind: ActivityKind.budget,
        title: budget.isOver
            ? 'Over your grocery budget'
            : 'Almost at your grocery budget',
        body:
            '${(budget.ratio * 100).round()}% used with '
            '${budget.daysLeft} days to go.',
      ),
    );
  }
  return entries..sort((a, b) => a.kind.index.compareTo(b.kind.index));
}

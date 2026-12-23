import 'package:equatable/equatable.dart';

import 'group.dart';
import 'people.dart';
import 'tab_book.dart';

enum ActivityKind { expense, payment, comment }

/// One line of the feed. [impact] is what it changed for the user.
class Activity extends Equatable {
  const Activity({
    required this.id,
    required this.kind,
    required this.date,
    required this.actor,
    required this.subject,
    required this.group,
    required this.targetId,
    this.other,
    this.cents = 0,
    this.impact = 0,
  });

  final String id;
  final ActivityKind kind;
  final DateTime date;
  final String actor;

  /// Expense title or comment text.
  final String subject;
  final Group group;

  /// Expense or payment id.
  final String targetId;

  /// Receiver of a payment.
  final String? other;
  final int cents;
  final int impact;

  @override
  List<Object?> get props => [id, date, subject, cents, impact];
}

/// Everything that happened in the user's groups, newest first.
List<Activity> buildActivity(TabBook book) => [
  for (final e in book.expenses)
    if (book.group(e.groupId) case final group?)
      Activity(
        id: 'e-${e.id}',
        kind: ActivityKind.expense,
        date: e.date,
        actor: e.createdBy,
        subject: e.title,
        group: group,
        targetId: e.id,
        cents: e.total,
        impact: e.impactOn(me),
      ),
  for (final p in book.payments)
    if (book.group(p.groupId) case final group?)
      Activity(
        id: 'p-${p.id}',
        kind: ActivityKind.payment,
        date: p.date,
        actor: p.from,
        subject: '',
        group: group,
        targetId: p.id,
        other: p.to,
        cents: p.cents,
      ),
  for (final c in book.comments)
    if (book.expense(c.expenseId) case final expense?)
      if (book.group(expense.groupId) case final group?)
        Activity(
          id: 'c-${c.id}',
          kind: ActivityKind.comment,
          date: c.date,
          actor: c.author,
          subject: c.text,
          group: group,
          targetId: expense.id,
        ),
]..sort((a, b) => b.date.compareTo(a.date));

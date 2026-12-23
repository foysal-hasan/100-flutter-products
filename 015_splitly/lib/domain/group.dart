import 'package:splitly/core/core.dart';

import 'money.dart';
import 'people.dart';
import 'split.dart';

class Group extends Entity {
  const Group({
    required this.id,
    required this.name,
    required this.kind,
    required this.color,
    required this.members,
    this.currency = Currency.usd,
    this.simplifies = true,
    this.isArchived = false,
  });

  @override
  final String id;
  final String name;
  final GroupKind kind;
  final int color;

  /// Person ids, [me] first.
  final List<String> members;
  final Currency currency;

  /// Combines debts into the fewest payments.
  final bool simplifies;
  final bool isArchived;

  Group copyWith({List<String>? members, bool? isArchived}) => Group(
    id: id,
    name: name,
    kind: kind,
    color: color,
    members: members ?? this.members,
    currency: currency,
    simplifies: simplifies,
    isArchived: isArchived ?? this.isArchived,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    kind,
    color,
    members,
    currency,
    simplifies,
    isArchived,
  ];
}

enum ExpenseCategory {
  food('Food'),
  groceries('Groceries'),
  transport('Transport'),
  lodging('Lodging'),
  bills('Bills'),
  fun('Fun'),
  shopping('Shopping'),
  other('Other');

  const ExpenseCategory(this.label);

  final String label;
}

class Expense extends Entity {
  const Expense({
    required this.id,
    required this.groupId,
    required this.title,
    required this.category,
    required this.paidBy,
    required this.shares,
    required this.date,
    required this.createdBy,
    this.split = const SplitDraft(),
    this.note = '',
    this.repeatId,
  });

  @override
  final String id;
  final String groupId;
  final String title;
  final ExpenseCategory category;

  /// Cents paid by each person. Several people can pay together.
  final Map<String, int> paidBy;

  /// Cents owed by each person. Adds up to the same total as [paidBy].
  final Map<String, int> shares;
  final DateTime date;
  final String createdBy;

  /// What the user entered to arrive at [shares].
  final SplitDraft split;
  final String note;

  /// Repeating expense this one was created from.
  final String? repeatId;

  int get total => shares.values.fold(0, (s, v) => s + v);

  /// What the expense changed for [person]: positive when others owe them.
  int impactOn(String person) => (paidBy[person] ?? 0) - (shares[person] ?? 0);

  bool involves(String person) =>
      paidBy.containsKey(person) || shares.containsKey(person);

  Expense copyWith({String? id, DateTime? date, String? repeatId}) => Expense(
    id: id ?? this.id,
    groupId: groupId,
    title: title,
    category: category,
    paidBy: paidBy,
    shares: shares,
    date: date ?? this.date,
    createdBy: createdBy,
    split: split,
    note: note,
    repeatId: repeatId ?? this.repeatId,
  );

  @override
  List<Object?> get props => [
    id,
    groupId,
    title,
    category,
    paidBy,
    shares,
    date,
    createdBy,
    split,
    note,
    repeatId,
  ];
}

enum PaymentMethod {
  cash('Cash'),
  transfer('Bank transfer'),
  other('Other');

  const PaymentMethod(this.label);

  final String label;
}

/// Money handed over to settle a debt.
class Payment extends Entity {
  const Payment({
    required this.id,
    required this.groupId,
    required this.from,
    required this.to,
    required this.cents,
    required this.date,
    this.method = PaymentMethod.cash,
    this.note = '',
  });

  @override
  final String id;
  final String groupId;
  final String from;
  final String to;
  final int cents;
  final DateTime date;
  final PaymentMethod method;
  final String note;

  @override
  List<Object?> get props => [id, groupId, from, to, cents, date, method, note];
}

class Comment extends Entity {
  const Comment({
    required this.id,
    required this.expenseId,
    required this.author,
    required this.text,
    required this.date,
  });

  @override
  final String id;
  final String expenseId;
  final String author;
  final String text;
  final DateTime date;

  @override
  List<Object?> get props => [id, expenseId, author, text, date];
}

enum RepeatFrequency {
  weekly('Every week'),
  monthly('Every month');

  const RepeatFrequency(this.label);

  final String label;
}

/// An expense that is added again on a schedule.
class RepeatingExpense extends Entity {
  const RepeatingExpense({
    required this.id,
    required this.template,
    required this.frequency,
    required this.day,
    required this.nextDate,
    this.isPaused = false,
  });

  @override
  final String id;

  /// Copied for every occurrence.
  final Expense template;
  final RepeatFrequency frequency;

  /// Day of the month, so 31 returns after shorter months.
  final int day;
  final DateTime nextDate;
  final bool isPaused;

  bool isDue(DateTime now) =>
      !isPaused && !nextDate.dateOnly.isAfter(now.dateOnly);

  /// The due expense. Its id is stable, so it can never be added twice.
  Expense occurrence() => template.copyWith(
    id: '$id-${nextDate.year}-${nextDate.month}-${nextDate.day}',
    date: nextDate,
    repeatId: id,
  );

  RepeatingExpense advanced() => _copy(nextDate: _next(nextDate));

  /// Resuming skips the dates missed while paused.
  RepeatingExpense paused(bool value, DateTime now) {
    var date = nextDate;
    while (!value && date.dateOnly.isBefore(now.dateOnly)) {
      date = _next(date);
    }
    return _copy(nextDate: date, isPaused: value);
  }

  DateTime _next(DateTime d) {
    if (frequency == RepeatFrequency.weekly) {
      return DateTime(d.year, d.month, d.day + 7);
    }
    final last = DateTime(d.year, d.month + 2, 0).day;
    return DateTime(d.year, d.month + 1, day > last ? last : day);
  }

  RepeatingExpense _copy({required DateTime nextDate, bool? isPaused}) =>
      RepeatingExpense(
        id: id,
        template: template,
        frequency: frequency,
        day: day,
        nextDate: nextDate,
        isPaused: isPaused ?? this.isPaused,
      );

  @override
  List<Object?> get props => [id, template, frequency, day, nextDate, isPaused];
}

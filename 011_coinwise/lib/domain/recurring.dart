import 'package:coinwise/core/core.dart';

import 'entry.dart';
import 'money.dart';

enum Frequency {
  weekly('Weekly', 'week', 52),
  biweekly('Every 2 weeks', '2 weeks', 26),
  monthly('Monthly', 'month', 12),
  yearly('Yearly', 'year', 1);

  const Frequency(this.label, this.unit, this.perYear);

  final String label;
  final String unit;
  final int perYear;
}

/// A bill, subscription or pay cheque that repeats on a schedule.
class RecurringRule extends Entity {
  const RecurringRule({
    required this.id,
    required this.title,
    required this.amount,
    required this.categoryId,
    required this.walletId,
    required this.frequency,
    required this.anchor,
    required this.nextDue,
    this.isIncome = false,
    this.autoPost = false,
    this.isPaused = false,
  });

  @override
  final String id;
  final String title;
  final double amount;
  final String categoryId;
  final String walletId;
  final Frequency frequency;

  /// First scheduled date. Later dates derive from it, so a rule anchored on
  /// the 31st returns to the 31st after February.
  final DateTime anchor;
  final DateTime nextDue;
  final bool isIncome;

  /// Records the entry without asking when it falls due.
  final bool autoPost;
  final bool isPaused;

  double get monthlyAmount => cents(amount * frequency.perYear / 12);
  double get yearlyAmount => cents(amount * frequency.perYear);

  DateTime occurrence(int n) => switch (frequency) {
    Frequency.weekly => DateTime(anchor.year, anchor.month, anchor.day + 7 * n),
    Frequency.biweekly => DateTime(
      anchor.year,
      anchor.month,
      anchor.day + 14 * n,
    ),
    Frequency.monthly => _clamped(anchor.year, anchor.month + n),
    Frequency.yearly => _clamped(anchor.year + n, anchor.month),
  };

  DateTime _clamped(int year, int month) {
    final last = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, anchor.day > last ? last : anchor.day);
  }

  /// First scheduled date strictly after [day].
  DateTime nextAfter(DateTime day) {
    var n = 0;
    while (!occurrence(n).isAfter(day)) {
      n++;
    }
    return occurrence(n);
  }

  /// Unhandled dates up to and including today, oldest first.
  List<DateTime> dueDates(DateTime now) {
    if (isPaused) return const [];
    return [
      for (var d = nextDue; !d.dateOnly.isAfter(now.dateOnly); d = nextAfter(d))
        d,
    ];
  }

  /// Calendar days until due; negative when overdue.
  int daysUntilDue(DateTime now) => DateTime.utc(
    nextDue.year,
    nextDue.month,
    nextDue.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  /// Moves on by one occurrence, after posting or skipping.
  RecurringRule advanced() => copyWith(nextDue: nextAfter(nextDue));

  /// Resumes without back-posting what fell due during the pause.
  RecurringRule resumed(DateTime now) => copyWith(
    isPaused: false,
    nextDue: nextDue.dateOnly.isBefore(now.dateOnly)
        ? nextAfter(DateTime(now.year, now.month, now.day - 1))
        : nextDue,
  );

  /// Entry for the occurrence on [due]. The id is stable, so one occurrence
  /// can never be recorded twice.
  Entry entryFor(DateTime due) => Entry(
    id: '$id-${due.year}-${due.month}-${due.day}',
    title: title,
    amount: amount,
    categoryId: categoryId,
    walletId: walletId,
    date: DateTime(due.year, due.month, due.day),
    isIncome: isIncome,
    ruleId: id,
  );

  RecurringRule copyWith({DateTime? nextDue, bool? isPaused}) => RecurringRule(
    id: id,
    title: title,
    amount: amount,
    categoryId: categoryId,
    walletId: walletId,
    frequency: frequency,
    anchor: anchor,
    nextDue: nextDue ?? this.nextDue,
    isIncome: isIncome,
    autoPost: autoPost,
    isPaused: isPaused ?? this.isPaused,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    amount,
    categoryId,
    walletId,
    frequency,
    anchor,
    nextDue,
    isIncome,
    autoPost,
    isPaused,
  ];
}

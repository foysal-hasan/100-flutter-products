import 'package:vaultbank/core/core.dart';

enum PaymentFrequency {
  once('Once'),
  weekly('Every week'),
  monthly('Every month');

  const PaymentFrequency(this.label);

  final String label;
}

/// A payment that leaves on its own on a given day.
class ScheduledPayment extends Entity {
  const ScheduledPayment({
    required this.id,
    required this.payeeId,
    required this.accountId,
    required this.amount,
    required this.frequency,
    required this.day,
    required this.nextDate,
    this.note = '',
    this.failedOn,
    this.isPaused = false,
  });

  @override
  final String id;
  final String payeeId;
  final String accountId;
  final double amount;
  final PaymentFrequency frequency;

  /// Chosen day of the month, so 31 returns after shorter months.
  final int day;
  final DateTime nextDate;
  final String note;

  /// Last attempt that had no cover. Cleared by a successful payment.
  final DateTime? failedOn;
  final bool isPaused;

  bool isDue(DateTime now) =>
      !isPaused && !nextDate.dateOnly.isAfter(now.dateOnly);

  /// Next date after a payment, or null when a one-off is complete.
  DateTime? get following => switch (frequency) {
    PaymentFrequency.once => null,
    PaymentFrequency.weekly => DateTime(
      nextDate.year,
      nextDate.month,
      nextDate.day + 7,
    ),
    PaymentFrequency.monthly => _monthAfter(nextDate),
  };

  DateTime _monthAfter(DateTime d) {
    final last = DateTime(d.year, d.month + 2, 0).day;
    return DateTime(d.year, d.month + 1, day > last ? last : day);
  }

  ScheduledPayment paid() => _copy(nextDate: following ?? nextDate);

  ScheduledPayment failed(DateTime now) =>
      _copy(nextDate: nextDate, failedOn: now.dateOnly);

  /// Resuming skips the dates missed while paused.
  ScheduledPayment paused(bool value, DateTime now) {
    var date = nextDate;
    if (!value) {
      while (date.dateOnly.isBefore(now.dateOnly)) {
        final next = _copy(nextDate: date).following;
        if (next == null) {
          date = now.dateOnly;
          break;
        }
        date = next;
      }
    }
    return _copy(nextDate: date, isPaused: value);
  }

  ScheduledPayment _copy({
    required DateTime nextDate,
    DateTime? failedOn,
    bool? isPaused,
  }) => ScheduledPayment(
    id: id,
    payeeId: payeeId,
    accountId: accountId,
    amount: amount,
    frequency: frequency,
    day: day,
    nextDate: nextDate,
    note: note,
    failedOn: failedOn,
    isPaused: isPaused ?? this.isPaused,
  );

  @override
  List<Object?> get props => [
    id,
    payeeId,
    accountId,
    amount,
    frequency,
    day,
    nextDate,
    note,
    failedOn,
    isPaused,
  ];
}

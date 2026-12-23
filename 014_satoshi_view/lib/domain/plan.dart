import 'package:satoshi_view/core/core.dart';

enum PlanFrequency {
  weekly('Weekly', 52),
  biweekly('Biweekly', 26),
  monthly('Monthly', 12);

  const PlanFrequency(this.label, this.perYear);

  final String label;
  final int perYear;

  /// Date [n] steps after [start]. Months clamp to their last day.
  DateTime step(DateTime start, int n) {
    if (this == monthly) {
      final last = DateTime(start.year, start.month + n + 1, 0).day;
      return DateTime(
        start.year,
        start.month + n,
        start.day > last ? last : start.day,
      );
    }
    final days = this == weekly ? 7 : 14;
    return DateTime(start.year, start.month, start.day + days * n);
  }
}

/// A fixed USD amount that buys one coin on a schedule.
class SavingsPlan extends Entity {
  const SavingsPlan({
    required this.id,
    required this.coinId,
    required this.walletId,
    required this.amount,
    required this.frequency,
    required this.start,
    required this.nextDate,
    this.isPaused = false,
  });

  @override
  final String id;
  final String coinId;
  final String walletId;

  /// USD per purchase.
  final double amount;
  final PlanFrequency frequency;
  final DateTime start;
  final DateTime nextDate;
  final bool isPaused;

  bool isDue(DateTime now) => !isPaused && !nextDate.isAfter(now);

  double get monthlyAmount => amount * frequency.perYear / 12;

  DateTime _after(DateTime day) {
    var n = 0;
    while (!frequency.step(start, n).isAfter(day)) {
      n++;
    }
    return frequency.step(start, n);
  }

  SavingsPlan advanced() => _copy(nextDate: _after(nextDate));

  /// Resuming skips what was missed during the pause.
  SavingsPlan paused(bool value, DateTime now) => _copy(
    isPaused: value,
    nextDate: !value && nextDate.isBefore(now.dateOnly)
        ? _after(DateTime(now.year, now.month, now.day - 1))
        : nextDate,
  );

  SavingsPlan _copy({DateTime? nextDate, bool? isPaused}) => SavingsPlan(
    id: id,
    coinId: coinId,
    walletId: walletId,
    amount: amount,
    frequency: frequency,
    start: start,
    nextDate: nextDate ?? this.nextDate,
    isPaused: isPaused ?? this.isPaused,
  );

  @override
  List<Object?> get props => [
    id,
    coinId,
    walletId,
    amount,
    frequency,
    start,
    nextDate,
    isPaused,
  ];
}

/// Result of buying regularly compared with buying everything on day one.
class PlanBacktest {
  PlanBacktest({
    required List<double> closes,
    required double amount,
    required PlanFrequency frequency,
    required int days,
  }) {
    final history = closes.length <= days
        ? closes
        : closes.sublist(closes.length - days);
    final gap = 365 / frequency.perYear;
    var coins = 0.0;
    var next = 0.0;
    for (final (i, price) in history.indexed) {
      if (i >= next) {
        coins += amount / price;
        invested += amount;
        purchases++;
        next += gap;
      }
      values.add(coins * price);
      investedCurve.add(invested);
    }
    value = coins * history.last;
    lumpSumValue = invested / history.first * history.last;
    averagePrice = coins == 0 ? 0 : invested / coins;
  }

  double invested = 0;
  int purchases = 0;
  late final double value;
  late final double lumpSumValue;
  late final double averagePrice;

  /// Worth and money put in at the end of each day.
  final List<double> values = [];
  final List<double> investedCurve = [];

  double get profit => value - invested;
  double get returnRate => invested == 0 ? 0 : value / invested - 1;
}

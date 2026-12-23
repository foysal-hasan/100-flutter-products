import 'package:budgetbee/core/core.dart';

import 'money.dart';

/// The share of a purchase paid from one envelope.
class SpendPart extends Equatable {
  const SpendPart(this.envelopeId, this.amount);

  final String envelopeId;
  final double amount;

  @override
  List<Object?> get props => [envelopeId, amount];
}

class Spend extends Entity {
  const Spend({
    required this.id,
    required this.payee,
    required this.date,
    required this.splits,
    this.memo = '',
    this.cleared = false,
    this.billId,
  });

  @override
  final String id;
  final String payee;
  final DateTime date;
  final List<SpendPart> splits;
  final String memo;

  /// Whether the purchase was matched to a bank statement.
  final bool cleared;

  /// Set when the expense was created by paying a bill.
  final String? billId;

  double get amount => sumMoney(splits.map((s) => s.amount));

  bool get isSplit => splits.length > 1;

  double amountFrom(String envelopeId) => sumMoney(
    splits.where((s) => s.envelopeId == envelopeId).map((s) => s.amount),
  );

  Spend copyWith({String? id, DateTime? date, bool? cleared}) => Spend(
    id: id ?? this.id,
    payee: payee,
    date: date ?? this.date,
    splits: splits,
    memo: memo,
    cleared: cleared ?? this.cleared,
    billId: billId,
  );

  @override
  List<Object?> get props => [id, payee, date, splits, memo, cleared, billId];
}

/// Explains why [splits] cannot be saved for [total], or null when valid.
String? validateSplits(List<SpendPart> splits, double total) {
  if (splits.isEmpty) return 'Choose an envelope';
  if (splits.map((s) => s.envelopeId).toSet().length != splits.length) {
    return 'Use each envelope once';
  }
  if (splits.any((s) => s.amount <= 0)) return 'Every part needs an amount';
  final left = roundCents(total - sumMoney(splits.map((s) => s.amount)));
  if (left > 0) return '${left.toStringAsFixed(2)} still to split';
  if (left < 0) return '${(-left).toStringAsFixed(2)} too much';
  return null;
}

enum SpendPeriod {
  all('Any time'),
  month('This month'),
  last30('Last 30 days'),
  last90('Last 90 days');

  const SpendPeriod(this.label);

  final String label;

  bool contains(DateTime date, DateTime now) => switch (this) {
    all => true,
    month => monthOf(date) == monthOf(now),
    last30 => daysBetween(date, now) < 30,
    last90 => daysBetween(date, now) < 90,
  };
}

enum SpendSort {
  newest('Newest first'),
  oldest('Oldest first'),
  largest('Largest first');

  const SpendSort(this.label);

  final String label;
}

class SpendFilter extends Equatable {
  const SpendFilter({
    this.query = '',
    this.envelopeId,
    this.period = SpendPeriod.all,
    this.unclearedOnly = false,
    this.sort = SpendSort.newest,
  });

  final String query;
  final String? envelopeId;
  final SpendPeriod period;
  final bool unclearedOnly;
  final SpendSort sort;

  /// Number of narrowing options, excluding the search text.
  int get activeCount =>
      (envelopeId == null ? 0 : 1) +
      (period == SpendPeriod.all ? 0 : 1) +
      (unclearedOnly ? 1 : 0);

  SpendFilter withQuery(String query) => SpendFilter(
    query: query,
    envelopeId: envelopeId,
    period: period,
    unclearedOnly: unclearedOnly,
    sort: sort,
  );

  List<Spend> apply(List<Spend> spends, DateTime now) {
    final needle = query.trim().toLowerCase();
    return spends
        .where(
          (s) =>
              (needle.isEmpty ||
                  s.payee.toLowerCase().contains(needle) ||
                  s.memo.toLowerCase().contains(needle)) &&
              (envelopeId == null ||
                  s.splits.any((p) => p.envelopeId == envelopeId)) &&
              (!unclearedOnly || !s.cleared) &&
              period.contains(s.date, now),
        )
        .toList()
      ..sort(
        (a, b) => switch (sort) {
          SpendSort.newest => b.date.compareTo(a.date),
          SpendSort.oldest => a.date.compareTo(b.date),
          SpendSort.largest => b.amount.compareTo(a.amount),
        },
      );
  }

  @override
  List<Object?> get props => [query, envelopeId, period, unclearedOnly, sort];
}

/// Comma-separated export with one row per split.
String spendsToCsv(List<Spend> spends, String Function(String id) envelope) {
  String cell(String value) => value.contains(RegExp('[",\n]'))
      ? '"${value.replaceAll('"', '""')}"'
      : value;
  return [
    'Date,Payee,Envelope,Amount,Cleared,Memo',
    for (final s in spends)
      for (final part in s.splits)
        [
          Fmt.pattern('yyyy-MM-dd', s.date),
          cell(s.payee),
          cell(envelope(part.envelopeId)),
          part.amount.toStringAsFixed(2),
          s.cleared ? 'yes' : 'no',
          cell(s.memo),
        ].join(','),
  ].join('\n');
}

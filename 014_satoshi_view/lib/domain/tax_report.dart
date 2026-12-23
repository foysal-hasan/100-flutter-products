import 'ledger.dart';

/// Capital gains and income of one calendar year.
class TaxReport {
  TaxReport(Ledger ledger, this.year)
    : disposals =
          ledger.disposals.where((d) => d.disposed.year == year).toList()
            ..sort((a, b) => b.disposed.compareTo(a.disposed)),
      income = _cents(
        ledger.income
            .where((i) => i.$1.year == year)
            .fold<double>(0, (s, i) => s + i.$2),
      );

  final int year;

  /// Newest first.
  final List<Disposal> disposals;

  /// Rewards at their value on arrival.
  final double income;

  double get proceeds => _sum((d) => d.proceeds);
  double get cost => _sum((d) => d.cost);
  double get gain => _cents(proceeds - cost);
  double get longTermGain => _sum((d) => d.isLongTerm ? d.gain : 0);
  double get shortTermGain => _cents(gain - longTermGain);

  double _sum(double Function(Disposal d) value) =>
      _cents(disposals.fold<double>(0, (s, d) => s + value(d)));

  static double _cents(double value) => (value * 100).round() / 100;

  /// One line per disposal, ready for a spreadsheet.
  String toCsv() {
    String day(DateTime d) => d.toIso8601String().substring(0, 10);
    return [
      'Coin,Amount,Acquired,Disposed,Cost USD,Proceeds USD,Gain USD,Term',
      for (final d in disposals)
        [
          d.coinId,
          d.amount.toStringAsFixed(8),
          day(d.acquired),
          day(d.disposed),
          d.cost.toStringAsFixed(2),
          d.proceeds.toStringAsFixed(2),
          d.gain.toStringAsFixed(2),
          d.isLongTerm ? 'long' : 'short',
        ].join(','),
    ].join('\r\n');
  }
}

/// Years with disposals or income, newest first, always with [current].
List<int> reportYears(Ledger ledger, int current) => {
  current,
  for (final d in ledger.disposals) d.disposed.year,
  for (final (date, _) in ledger.income) date.year,
}.toList()..sort((a, b) => b - a);

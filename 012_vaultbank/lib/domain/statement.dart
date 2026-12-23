import 'account.dart';
import 'money.dart';
import 'transaction.dart';

/// Monthly statement of one account. Opening and closing balances are worked
/// out backwards from the current balance.
class Statement {
  Statement({
    required this.account,
    required this.month,
    required Iterable<BankTransaction> transactions,
  }) : lines =
           transactions
               .where((t) => t.accountId == account.id && t.isInMonth(month))
               .toList()
             ..sort((a, b) => a.date.compareTo(b.date)),
       closing = cents(
         account.balance -
             sumCents([
               for (final t in transactions)
                 if (t.accountId == account.id &&
                     !t.date.isBefore(DateTime(month.year, month.month + 1)))
                   t.amount,
             ]),
       );

  final Account account;
  final DateTime month;

  /// Oldest first.
  final List<BankTransaction> lines;
  final double closing;

  double get moneyIn =>
      sumCents(lines.where((t) => t.amount > 0).map((t) => t.amount));
  double get moneyOut =>
      -sumCents(lines.where((t) => t.amount < 0).map((t) => t.amount));
  double get opening => cents(closing - moneyIn + moneyOut);

  /// Balance after each line.
  List<double> get running {
    var balance = opening;
    return [for (final t in lines) balance = cents(balance + t.amount)];
  }

  /// RFC 4180 CSV of the statement.
  String toCsv() {
    final balances = running;
    String field(String v) =>
        v.contains(RegExp('[",\n]')) ? '"${v.replaceAll('"', '""')}"' : v;
    return [
      'Date,Description,Category,Amount,Balance,Reference',
      for (final (i, t) in lines.indexed)
        [
          t.date.toIso8601String().substring(0, 10),
          field(t.title),
          field(t.category),
          t.amount.toStringAsFixed(2),
          balances[i].toStringAsFixed(2),
          t.reference,
        ].join(','),
    ].join('\r\n');
  }
}

/// Months with activity on [accountId], newest first.
List<DateTime> statementMonths(
  Iterable<BankTransaction> items,
  String accountId,
) => {
  for (final t in items)
    if (t.accountId == accountId) DateTime(t.date.year, t.date.month),
}.toList()..sort((a, b) => b.compareTo(a));

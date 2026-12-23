import 'package:vaultbank/core/core.dart';

import 'account.dart';
import 'bank_card.dart';
import 'money.dart';
import 'payment.dart';
import 'schedule.dart';
import 'transaction.dart';

/// Snapshot of the customer's products, with rules that span them.
class Bank {
  Bank({
    this.accounts = const [],
    this.cards = const [],
    List<BankTransaction> transactions = const [],
    this.payees = const [],
    this.vaults = const [],
    this.scheduled = const [],
    this.disputes = const [],
  }) : transactions = [...transactions]
         ..sort((a, b) => b.date.compareTo(a.date));

  final List<Account> accounts;
  final List<BankCard> cards;

  /// Newest first.
  final List<BankTransaction> transactions;
  final List<Payee> payees;
  final List<Vault> vaults;
  final List<ScheduledPayment> scheduled;
  final List<Dispute> disputes;

  Account? account(String? id) => _find(accounts, id);
  BankCard? card(String? id) => _find(cards, id);
  Payee? payee(String? id) => _find(payees, id);
  BankTransaction? transaction(String? id) => _find(transactions, id);

  T? _find<T extends Entity>(List<T> items, String? id) =>
      items.where((e) => e.id == id).firstOrNull;

  double get inVaults => sumCents(vaults.map((v) => v.saved));
  double get total =>
      cents(sumCents(accounts.map((a) => a.balance)) + inVaults);

  double spentIn(DateTime month) => -sumCents([
    for (final t in transactions)
      if (t.isSpending && t.isInMonth(month)) t.amount,
  ]);

  double receivedIn(DateTime month) => sumCents([
    for (final t in transactions)
      if (!t.isOutgoing && t.category != 'Transfer' && t.isInMonth(month))
        t.amount,
  ]);

  /// Spending per category in [month], largest first.
  List<MapEntry<String, double>> spendingByCategory(DateTime month) {
    final totals = <String, double>{};
    for (final t in transactions) {
      if (!t.isSpending || !t.isInMonth(month)) continue;
      totals[t.category] = cents((totals[t.category] ?? 0) - t.amount);
    }
    return totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }

  List<BankTransaction> paymentsTo(String payeeId) =>
      transactions.where((t) => t.payeeId == payeeId).toList();

  /// Favourites first, then the most recently paid.
  List<Payee> get sortedPayees {
    DateTime last(Payee p) => paymentsTo(p.id).firstOrNull?.date ?? p.addedAt;
    return [...payees]..sort((a, b) {
      if (a.isFavourite != b.isFavourite) return a.isFavourite ? -1 : 1;
      return last(b).compareTo(last(a));
    });
  }

  /// Scheduled payments that will leave before [end], soonest first.
  List<ScheduledPayment> upcoming(DateTime end) =>
      scheduled.where((s) => !s.isPaused && s.nextDate.isBefore(end)).toList()
        ..sort((a, b) => a.nextDate.compareTo(b.nextDate));

  /// Spare change of card purchases since the last sweep into [vault].
  double roundUpsFor(Vault vault) {
    final from = vault.roundUpsFrom;
    if (from == null) return 0;
    return sumCents([
      for (final t in transactions)
        if (t.cardId != null && t.isOutgoing && t.date.isAfter(from))
          roundUp(t.amount),
    ]);
  }

  /// Distance from [amount] to the next whole unit. Zero for whole amounts.
  static double roundUp(double amount) {
    final pence = (amount.abs() * 100).round() % 100;
    return pence == 0 ? 0 : (100 - pence) / 100;
  }
}

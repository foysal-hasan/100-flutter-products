import 'budget.dart';
import 'category.dart';
import 'entry.dart';
import 'ledger.dart';
import 'money.dart';
import 'period.dart';
import 'recurring.dart';
import 'wallet.dart';

/// Snapshot of everything the user tracks, with cross-collection rules.
class Books {
  Books({
    this.entries = const [],
    this.categories = const [],
    this.wallets = const [],
    this.transfers = const [],
    this.budgets = const [],
    this.rules = const [],
  });

  final List<Entry> entries;
  final List<Category> categories;
  final List<Wallet> wallets;
  final List<Transfer> transfers;
  final List<Budget> budgets;
  final List<RecurringRule> rules;

  late final Ledger ledger = Ledger(entries);
  late final Map<String, Category> _categories = {
    for (final c in categories) c.id: c,
  };
  late final Map<String, Wallet> _wallets = {for (final w in wallets) w.id: w};

  Category category(String id) => _categories[id] ?? Category.unknown;
  Wallet? wallet(String id) => _wallets[id];
  String walletName(String id) => _wallets[id]?.name ?? 'Deleted account';

  List<Category> activeCategories({required bool income}) =>
      categories.where((c) => c.isIncome == income && !c.isArchived).toList();

  List<Wallet> get activeWallets =>
      wallets.where((w) => !w.isArchived).toList();

  /// Balance at the end of [asOf], or now when omitted.
  double balance(Wallet wallet, {DateTime? asOf}) {
    bool counts(DateTime d) => asOf == null || d.isBefore(asOf);
    return sumCents([
      wallet.openingBalance,
      for (final e in entries)
        if (e.walletId == wallet.id && counts(e.date)) e.signedAmount,
      for (final t in transfers)
        if (counts(t.date)) t.effectOn(wallet.id),
    ]);
  }

  double netWorth({DateTime? asOf}) =>
      sumCents(wallets.map((w) => balance(w, asOf: asOf)));

  bool walletInUse(String id) =>
      entries.any((e) => e.walletId == id) ||
      transfers.any((t) => t.fromId == id || t.toId == id) ||
      rules.any((r) => r.walletId == id);

  bool categoryInUse(String id) =>
      entries.any((e) => e.categoryId == id) ||
      budgets.any((b) => b.categoryId == id) ||
      rules.any((r) => r.categoryId == id);

  /// Budgets of [period], the most used first.
  List<BudgetStatus> budgetStatuses(Period period, DateTime now) =>
      [for (final b in budgets) BudgetStatus.of(b, ledger, period, now)]
        ..sort((a, b) => b.ratio.compareTo(a.ratio));

  /// Expense categories that do not have a budget yet.
  List<Category> get unbudgeted => activeCategories(
    income: false,
  ).where((c) => !budgets.any((b) => b.categoryId == c.id)).toList();

  /// Rules that are active, soonest first.
  List<RecurringRule> get schedule =>
      rules.where((r) => !r.isPaused).toList()
        ..sort((a, b) => a.nextDue.compareTo(b.nextDue));

  /// Rules due by [now] that need a confirmation.
  List<RecurringRule> waiting(DateTime now) =>
      schedule.where((r) => !r.autoPost && r.daysUntilDue(now) <= 0).toList();

  /// The category used most often, the best guess for a new entry.
  String? favouriteCategory({required bool income}) {
    final active = activeCategories(income: income);
    if (active.isEmpty) return null;
    int uses(Category c) => entries.where((e) => e.categoryId == c.id).length;
    return active.reduce((a, b) => uses(b) > uses(a) ? b : a).id;
  }

  /// Bills still to be paid before [end], including overdue ones.
  double billsUntil(DateTime end) => sumCents([
    for (final r in schedule)
      if (!r.isIncome)
        for (var d = r.nextDue; d.isBefore(end); d = r.nextAfter(d)) r.amount,
  ]);

  /// Average expense per period of [categoryId] over the [count] periods
  /// before [period]. Suggests a budget.
  double averageSpend(String categoryId, Period period, {int count = 3}) {
    final total = sumCents([
      for (var i = 1; i <= count; i++)
        ledger
            .within(period.shift(-i))
            .where((e) => e.categoryId == categoryId)
            .expense,
    ]);
    return cents(total / count);
  }
}

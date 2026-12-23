import 'balances.dart';
import 'group.dart';
import 'money.dart';
import 'people.dart';

/// Snapshot of all groups, people and money, with rules that span them.
class TabBook {
  TabBook({
    this.people = const [],
    this.groups = const [],
    List<Expense> expenses = const [],
    List<Payment> payments = const [],
    this.comments = const [],
    this.repeating = const [],
    this.userName = 'You',
  }) : expenses = [...expenses]..sort((a, b) => b.date.compareTo(a.date)),
       payments = [...payments]..sort((a, b) => b.date.compareTo(a.date));

  final List<Person> people;
  final List<Group> groups;

  /// Newest first.
  final List<Expense> expenses;
  final List<Payment> payments;
  final List<Comment> comments;
  final List<RepeatingExpense> repeating;

  /// Full name of the signed-in user, for avatars and exports.
  final String userName;

  late final Map<String, Person> _people = {for (final p in people) p.id: p};

  Group? group(String id) => groups.where((g) => g.id == id).firstOrNull;
  Expense? expense(String id) => expenses.where((e) => e.id == id).firstOrNull;
  Person? person(String id) => _people[id];

  /// `You` for the user, the first name for everyone else.
  String nameOf(String id) =>
      id == me ? 'You' : _people[id]?.firstName ?? 'Someone';

  /// [nameOf] for use inside a sentence.
  String inlineNameOf(String id) => id == me ? 'you' : nameOf(id);

  String fullNameOf(String id) =>
      id == me ? userName : _people[id]?.name ?? 'Someone';

  List<Expense> expensesOf(String groupId) =>
      expenses.where((e) => e.groupId == groupId).toList();
  List<Payment> paymentsOf(String groupId) =>
      payments.where((p) => p.groupId == groupId).toList();

  Map<String, int> balancesIn(Group group) =>
      balancesOf(expensesOf(group.id), paymentsOf(group.id));

  int myBalanceIn(Group group) => balancesIn(group)[me] ?? 0;

  List<Debt> debtsIn(Group group) => group.simplifies
      ? simplify(balancesIn(group))
      : directDebts(expensesOf(group.id), paymentsOf(group.id));

  bool isSettled(Group group) => balancesIn(group).values.every((v) => v == 0);

  /// Debts between the user and [personId] per group. Archived groups count
  /// too, because the money is still owed.
  List<(Group, Debt)> debtsWith(String personId) => [
    for (final g in groups)
      for (final d in debtsIn(g))
        if (d.involves(me) && d.involves(personId)) (g, d),
  ];

  /// Net cents per currency with [personId]. Positive means they owe the user.
  Map<Currency, int> balanceWith(String personId) {
    final totals = <Currency, int>{};
    for (final (g, d) in debtsWith(personId)) {
      totals[g.currency] =
          (totals[g.currency] ?? 0) + (d.to == me ? d.cents : -d.cents);
    }
    return totals..removeWhere((_, v) => v == 0);
  }

  /// What others owe the user and what the user owes, per currency. Different
  /// currencies are never added up.
  Map<Currency, ({int owed, int owing})> get totals {
    final result = <Currency, ({int owed, int owing})>{};
    for (final g in groups) {
      final net = myBalanceIn(g);
      if (net == 0) continue;
      final old = result[g.currency] ?? (owed: 0, owing: 0);
      result[g.currency] = net > 0
          ? (owed: old.owed + net, owing: old.owing)
          : (owed: old.owed, owing: old.owing - net);
    }
    return result;
  }

  /// Why [personId] cannot leave [group], or null when they can.
  String? leaveProblem(Group group, String personId) {
    final balance = balancesIn(group)[personId] ?? 0;
    if (balance == 0) return null;
    return balance > 0
        ? '${nameOf(personId)} still gets ${group.currency.format(balance)}'
        : '${nameOf(personId)} still owes ${group.currency.format(-balance)}';
  }

  bool isInAnyGroup(String personId) =>
      groups.any((g) => g.members.contains(personId)) ||
      expenses.any((e) => e.involves(personId));
}

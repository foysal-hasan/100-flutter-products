import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import 'group.dart';
import 'split.dart';

/// One payment that is still to be made.
class Debt extends Equatable {
  const Debt(this.from, this.to, this.cents);

  final String from;
  final String to;
  final int cents;

  bool involves(String person) => from == person || to == person;

  @override
  List<Object?> get props => [from, to, cents];
}

/// Net cents per person. Positive means the group owes them.
Map<String, int> balancesOf(
  Iterable<Expense> expenses,
  Iterable<Payment> payments,
) {
  final net = <String, int>{};
  void add(String person, int cents) =>
      net[person] = (net[person] ?? 0) + cents;
  for (final e in expenses) {
    e.paidBy.forEach(add);
    e.shares.forEach((person, cents) => add(person, -cents));
  }
  for (final p in payments) {
    add(p.from, p.cents);
    add(p.to, -p.cents);
  }
  return net;
}

/// A short list of payments that clears [balances].
List<Debt> simplify(Map<String, int> balances) {
  final net = {...balances};
  final debts = <Debt>[];
  while (net.values.any((v) => v > 0)) {
    final to = net.entries.reduce((a, b) => a.value >= b.value ? a : b);
    final from = net.entries.reduce((a, b) => a.value <= b.value ? a : b);
    final cents = math.min(to.value, -from.value);
    if (cents <= 0) break;
    debts.add(Debt(from.key, to.key, cents));
    net[to.key] = to.value - cents;
    net[from.key] = from.value + cents;
  }
  return debts;
}

/// Debts exactly as they arose, netted per pair of people.
List<Debt> directDebts(Iterable<Expense> expenses, Iterable<Payment> payments) {
  // Keyed by the pair in alphabetical order; positive means the first owes.
  final pairs = <(String, String), int>{};
  void owe(String from, String to, int cents) {
    if (from == to || cents == 0) return;
    final isOrdered = from.compareTo(to) < 0;
    final key = isOrdered ? (from, to) : (to, from);
    pairs[key] = (pairs[key] ?? 0) + (isOrdered ? cents : -cents);
  }

  for (final e in expenses) {
    e.shares.forEach(
      (person, cents) => splitByWeights(
        cents,
        e.paidBy,
      ).forEach((payer, part) => owe(person, payer, part)),
    );
  }
  for (final p in payments) {
    owe(p.to, p.from, p.cents);
  }
  return [
    for (final MapEntry(:key, :value) in pairs.entries)
      if (value > 0)
        Debt(key.$1, key.$2, value)
      else if (value < 0)
        Debt(key.$2, key.$1, -value),
  ]..sort((a, b) => b.cents.compareTo(a.cents));
}

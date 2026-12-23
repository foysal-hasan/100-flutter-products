import 'package:coinwise/core/core.dart';

import 'seed_tables.dart';

/// Six months of plausible history, dated relative to today.
final MockSeed mockSeed = () {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  return <String, List<Json>>{
    'entries': [..._spending(today), ..._posted(today)],
    'categories': categoriesSeed,
    'wallets': walletsSeed,
    'transfers': _transfers(today),
    'budgets': budgetsSeed,
    'recurring': [for (final r in rulesSeed) _rule(r, today)],
  };
}();

String _iso(DateTime day, int daysAgo, [int hour = 0]) =>
    DateTime(day.year, day.month, day.day - daysAgo, hour).toIso8601String();

List<Json> _spending(DateTime today) => [
  for (final (h, (title, base, category, wallet, every, last, hour))
      in habitsSeed.indexed)
    for (var n = 0; last + n * every < 180; n++)
      {
        'id': 'e$h-$n',
        'title': title,
        'amount': (base * (100 + ((n * 7 + h * 3) % 9 - 4) * 5)).round() / 100,
        'categoryId': category,
        'walletId': wallet,
        'date': _iso(today, last + n * every, n == 0 && last == 0 ? 0 : hour),
      },
  for (final (i, (title, amount, category, wallet, ago, income, note, receipt))
      in oneOffsSeed.indexed)
    {
      'id': 'x$i',
      'title': title,
      'amount': amount,
      'categoryId': category,
      'walletId': wallet,
      'date': _iso(today, ago, ago == 0 ? 0 : 14),
      'isIncome': income,
      'note': note,
      'receipt': receipt,
    },
];

int _step(String frequency) => frequency == 'weekly' ? 7 : 14;

DateTime _past(String frequency, DateTime due, int n) => switch (frequency) {
  'yearly' => DateTime(due.year - n, due.month, due.day),
  'monthly' => DateTime(due.year, due.month - n, due.day > 28 ? 28 : due.day),
  _ => DateTime(due.year, due.month, due.day - n * _step(frequency)),
};

int _history(String frequency) => switch (frequency) {
  'yearly' => 1,
  'monthly' => 6,
  _ => 12,
};

Json _rule(
  (String, double, String, String, String, int, bool, bool, bool) rule,
  DateTime today,
) {
  final (
    title,
    amount,
    category,
    wallet,
    frequency,
    days,
    income,
    auto,
    paused,
  ) = rule;
  final due = DateTime(today.year, today.month, today.day + days);
  return {
    'id': 'r${rulesSeed.indexOf(rule)}',
    'title': title,
    'amount': amount,
    'categoryId': category,
    'walletId': wallet,
    'frequency': frequency,
    'anchor': _past(frequency, due, _history(frequency)).toIso8601String(),
    'nextDue': due.toIso8601String(),
    'isIncome': income,
    'autoPost': auto,
    'isPaused': paused,
  };
}

/// Entries that the recurring rules recorded so far.
List<Json> _posted(DateTime today) => [
  for (final (i, rule) in rulesSeed.indexed)
    if (!rule.$9)
      for (var n = 1; n <= _history(rule.$5); n++)
        if (_past(
              rule.$5,
              DateTime(today.year, today.month, today.day + rule.$6),
              n,
            )
            case final day when today.difference(day).inDays < 185)
          {
            'id': 'r$i-p$n',
            'title': rule.$1,
            'amount': rule.$2,
            'categoryId': rule.$3,
            'walletId': rule.$4,
            'date': day.toIso8601String(),
            'isIncome': rule.$7,
            'ruleId': 'r$i',
          },
];

List<Json> _transfers(DateTime today) => [
  for (var n = 0; n < 6; n++) ...[
    {
      'id': 'ts$n',
      'fromId': 'checking',
      'toId': 'savings',
      'amount': 900,
      'date': _iso(today, 9 + n * 30, 10),
      'note': 'Monthly saving',
    },
    {
      'id': 'tc$n',
      'fromId': 'checking',
      'toId': 'card',
      'amount': n == 1 ? 760 : 440,
      'date': _iso(today, 14 + n * 30, 10),
      'note': 'Card payment',
    },
    if (n.isEven)
      {
        'id': 'tw$n',
        'fromId': 'checking',
        'toId': 'cash',
        'amount': 40,
        'date': _iso(today, 21 + n * 30, 12),
        'note': 'ATM',
      },
  ],
];

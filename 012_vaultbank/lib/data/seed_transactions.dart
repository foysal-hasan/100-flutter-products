import 'package:vaultbank/core/core.dart';

/// Title, category, base amount, account, card, days between, days since last.
const _habits = <(String, String, double, String, String, int, int)>[
  ('Juniper Grocers', 'Food', 63.42, 'a1', 'c1', 7, 1),
  ('Brightloaf Bakery', 'Food', 6.85, 'a1', 'c1', 5, 0),
  ('Umami Corner', 'Food', 31.2, 'a1', 'c1', 13, 4),
  ('Orbit Cabs', 'Transport', 14.75, 'a1', 'c1', 11, 2),
  ('City Rail', 'Transport', 28.6, 'a3', 'c2', 17, 6),
  ('Fable Books', 'Shopping', 22.4, 'a1', 'c1', 24, 9),
  ('Alder Pharmacy', 'Health', 17.15, 'a1', 'c1', 29, 11),
  ('Palace Pictures', 'Leisure', 19.5, 'a1', 'c1', 21, 5),
];

/// Title, category, amount, account, card, payee, days ago, note.
const _once = <(String, String, double, String, String?, String?, int, String)>[
  ('Aria Air', 'Travel', -312.5, 'a3', 'c2', null, 12, ''),
  ('Kiteware jacket', 'Shopping', -118.9, 'a1', 'c1', null, 19, ''),
  ('Hotel Marlowe', 'Travel', -428, 'a3', 'c2', null, 41, ''),
  ('Refund from Kiteware', 'Income', 59.9, 'a1', 'c1', null, 33, ''),
  ('Mira Solberg', 'Payment', -64, 'a1', null, 'p1', 3, 'Concert tickets'),
  ('Theo Okafor', 'Payment', -27.5, 'a1', null, 'p2', 8, 'Lunch'),
  ('Theo Okafor', 'Payment', -120, 'a1', null, 'p2', 45, 'Cabin deposit'),
  ('Mira Solberg', 'Payment', -35, 'a1', null, 'p1', 52, 'Birthday gift'),
  ('To Rainy Day Savings', 'Transfer', -500, 'a1', null, null, 15, ''),
  ('From Everyday', 'Transfer', 500, 'a2', null, null, 15, ''),
  ('To Travel Pot', 'Transfer', -400, 'a1', null, null, 44, ''),
  ('From Everyday', 'Transfer', 400, 'a3', null, null, 44, ''),
];

/// Title, category, amount, account, payee, day offset, days between.
const _regular = <(String, String, double, String, String?, int, int)>[
  ('Halcyon Labs salary', 'Income', 2560, 'a1', null, 4, 14),
  ('Cedar Lane Rentals', 'Payment', -1450, 'a1', 'p3', 22, 30),
  ('Bright Steps Nursery', 'Payment', -85, 'a1', 'p5', 5, 7),
  ('Lena Duarte', 'Payment', -40, 'a1', 'p4', 14, 30),
  ('Voltline Energy', 'Bills', -74.1, 'a1', null, 10, 30),
  ('Streamly Plus', 'Bills', -11.99, 'a1', null, 7, 30),
  ('Northline Mobile', 'Bills', -24, 'a1', null, 13, 30),
  ('Monthly interest', 'Income', 41.18, 'a2', null, 16, 30),
];

/// Vault id and name, amount, days ago, note.
const _vaultMoves = <(String, String, double, int, String)>[
  ('v1', 'Kyoto in spring', 11.62, 9, 'Round-ups'),
  ('v1', 'Kyoto in spring', 200, 17, ''),
  ('v1', 'Kyoto in spring', 14.05, 31, 'Round-ups'),
  ('v1', 'Kyoto in spring', 200, 47, ''),
  ('v2', 'New bike', 150, 26, ''),
  ('v2', 'New bike', 150, 56, ''),
  ('v3', 'Kitchen refresh', 250, 38, ''),
];

List<Json> seedTransactions(DateTime now) {
  // Never in the future, whatever the time of day.
  String at(int days, int hour) {
    final date = DateTime(now.year, now.month, now.day - days, hour, 12);
    return (date.isAfter(now) ? now : date).toIso8601String();
  }

  return [
    for (final (h, (title, category, base, account, card, every, last))
        in _habits.indexed)
      for (var n = 0; last + n * every < 95; n++)
        {
          'id': 'h$h-$n',
          'title': title,
          'category': category,
          'amount':
              -(base * (100 + ((n * 5 + h * 3) % 9 - 4) * 6)).round() / 100,
          'accountId': account,
          'cardId': card,
          'date': at(last + n * every, 8 + (h * 3) % 13),
        },
    for (final (i, (title, category, amount, account, card, payee, days, note))
        in _once.indexed)
      {
        'id': 'o$i',
        'title': title,
        'category': category,
        'amount': amount,
        'accountId': account,
        'cardId': card,
        'payeeId': payee,
        'date': at(days, 10 + i % 9),
        'note': note,
      },
    for (final (i, (vault, name, amount, days, note)) in _vaultMoves.indexed)
      {
        'id': 'v$i',
        'title': 'To vault $name',
        'category': 'Transfer',
        'amount': -amount,
        'accountId': 'a1',
        'vaultId': vault,
        'date': at(days, 7),
        'note': note,
      },
    for (final (r, (title, category, amount, account, payee, last, every))
        in _regular.indexed)
      for (var n = 0; last + n * every < 95; n++)
        {
          'id': 'r$r-$n',
          'title': title,
          'category': category,
          'amount': amount,
          'accountId': account,
          'payeeId': payee,
          'date': at(last + n * every, 6),
        },
  ];
}

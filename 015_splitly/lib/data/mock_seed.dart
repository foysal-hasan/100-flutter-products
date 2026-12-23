import 'package:splitly/core/core.dart';

import '../domain/split.dart';
import 'seed_expenses.dart';

const _groups =
    <(String, String, String, int, String, bool, bool, List<String>)>[
      (
        'g1',
        'Lisbon long weekend',
        'trip',
        0xFFE8635F,
        'eur',
        true,
        false,
        ['me', 'priya', 'marco', 'elin'],
      ),
      (
        'g2',
        'Maple Street flat',
        'home',
        0xFF6C5CE7,
        'usd',
        true,
        false,
        ['me', 'jonas', 'tess'],
      ),
      (
        'g3',
        'Friday football',
        'club',
        0xFF00936F,
        'usd',
        false,
        false,
        ['me', 'marco', 'dev', 'sam', 'noor'],
      ),
      (
        'g4',
        'Tess turns thirty',
        'event',
        0xFFD9822B,
        'usd',
        true,
        false,
        ['me', 'jonas', 'noor', 'priya'],
      ),
      (
        'g5',
        'Cabin in the snow',
        'trip',
        0xFF2F7FB8,
        'usd',
        true,
        true,
        ['me', 'elin', 'sam'],
      ),
    ];

const _people = <(String, String, String)>[
  ('priya', 'Priya Raman', 'priya@example.com'),
  ('marco', 'Marco Bellini', 'marco@example.com'),
  ('elin', 'Elin Strand', 'elin@example.com'),
  ('jonas', 'Jonas Weber', 'jonas@example.com'),
  ('tess', 'Tess Holloway', 'tess@example.com'),
  ('dev', 'Dev Kapoor', ''),
  ('sam', 'Sam Okoro', 'sam@example.com'),
  ('noor', 'Noor Haddad', ''),
];

/// Group, from, to, cents, days ago, method.
const _payments = <(String, String, String, int, int, String)>[
  ('g2', 'me', 'tess', 4000, 20, 'transfer'),
  ('g2', 'jonas', 'me', 6500, 33, 'transfer'),
  ('g3', 'dev', 'me', 1290, 10, 'cash'),
  ('g5', 'sam', 'me', 11950, 61, 'transfer'),
  ('g5', 'elin', 'me', 100, 60, 'cash'),
];

final MockSeed mockSeed = () {
  final now = DateTime.now();
  String at(int days, [int hour = 12]) {
    final date = DateTime(now.year, now.month, now.day - days, hour);
    return (date.isAfter(now) ? now : date).toIso8601String();
  }

  List<String> membersOf(String group) =>
      _groups.firstWhere((g) => g.$1 == group).$8;

  Json expense(
    String id,
    (String, String, String, String, int, int, String) row,
  ) {
    final (group, title, category, payer, cents, days, note) = row;
    return {
      'id': id,
      'groupId': group,
      'title': title,
      'category': category,
      'paidBy': {payer: cents},
      'shares': splitEqually(cents, membersOf(group)),
      'date': at(days, 9 + cents % 11),
      'createdBy': payer,
      'note': note,
    };
  }

  return <String, List<Json>>{
    'people': [
      for (final (id, name, contact) in _people)
        {'id': id, 'name': name, 'contact': contact},
    ],
    'groups': [
      for (final (
            id,
            name,
            kind,
            color,
            currency,
            simplifies,
            archived,
            members,
          )
          in _groups)
        {
          'id': id,
          'name': name,
          'kind': kind,
          'color': color,
          'currency': currency,
          'simplifies': simplifies,
          'isArchived': archived,
          'members': members,
        },
    ],
    'expenses': [
      for (final (i, row) in equalExpenses.indexed) expense('x$i', row),
      ...specialExpenses(at),
    ],
    'payments': [
      for (final (i, (group, from, to, cents, days, method))
          in _payments.indexed)
        {
          'id': 'p$i',
          'groupId': group,
          'from': from,
          'to': to,
          'cents': cents,
          'date': at(days, 18),
          'method': method,
          'note': '',
        },
    ],
    'comments': [
      for (final (i, (expense, author, text, days)) in const [
        ('s1', 'marco', 'I only had the soup, thanks for sorting it', 2),
        (
          's1',
          'me',
          'Fixed, you are down to the soup and your share of wine',
          2,
        ),
        ('s2', 'priya', 'Worth every cent for that balcony', 5),
        ('x0', 'jonas', 'They raised the price again', 1),
      ].indexed)
        {
          'id': 'c$i',
          'expenseId': expense,
          'author': author,
          'text': text,
          'date': at(days, 20 + i % 3),
        },
    ],
    'repeating': [
      {
        'id': 'r1',
        'template': expense('', ('g2', 'Internet', 'bills', 'me', 4500, 0, '')),
        'frequency': 'monthly',
        'day': DateTime(now.year, now.month, now.day + 6).day,
        'nextDate': DateTime(
          now.year,
          now.month,
          now.day + 6,
        ).toIso8601String(),
      },
      {
        'id': 'r2',
        'template': expense('', (
          'g3',
          'Pitch booking',
          'fun',
          'dev',
          7500,
          0,
          '',
        )),
        'frequency': 'weekly',
        'day': DateTime(now.year, now.month, now.day + 1).day,
        'nextDate': DateTime(
          now.year,
          now.month,
          now.day + 1,
        ).toIso8601String(),
      },
    ],
  };
}();

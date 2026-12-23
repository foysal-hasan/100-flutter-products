import 'package:vaultbank/core/core.dart';

import 'seed_transactions.dart';

/// Three months of banking history, dated relative to now. Card and account
/// numbers are made up and start with digits no issuer uses.
final MockSeed mockSeed = () {
  final now = DateTime.now();
  String at(int days) =>
      DateTime(now.year, now.month, now.day + days).toIso8601String();
  String monthEnd(int months) =>
      DateTime(now.year, now.month + months + 1, 0).toIso8601String();
  return <String, List<Json>>{
    'accounts': [
      {
        'id': 'a1',
        'name': 'Everyday',
        'number': '44027735',
        'balance': 8240.55,
      },
      {
        'id': 'a2',
        'name': 'Rainy Day Savings',
        'number': '44029021',
        'balance': 21480.0,
      },
      {
        'id': 'a3',
        'name': 'Travel Pot',
        'number': '44024418',
        'balance': 1965.3,
      },
    ],
    'vaults': [
      {
        'id': 'v1',
        'name': 'Kyoto in spring',
        'icon': 'flight',
        'saved': 1840.0,
        'target': 3200.0,
        'deadline': monthEnd(4),
        'roundUpsFrom': at(-9),
      },
      {
        'id': 'v2',
        'name': 'New bike',
        'icon': 'bike',
        'saved': 910.0,
        'target': 900.0,
        'deadline': null,
        'roundUpsFrom': null,
      },
      {
        'id': 'v3',
        'name': 'Kitchen refresh',
        'icon': 'home',
        'saved': 650.0,
        'target': 5000.0,
        'deadline': monthEnd(11),
        'roundUpsFrom': null,
      },
    ],
    'cards': [
      {
        'id': 'c1',
        'label': 'Vault Debit',
        'number': '9902418800367735',
        'expiry': monthEnd(33),
        'accountId': 'a1',
        'monthlyLimit': 1500,
        'color': 0xFF14213D,
      },
      {
        'id': 'c2',
        'label': 'Voyager',
        'number': '9902570011294418',
        'expiry': monthEnd(14),
        'accountId': 'a3',
        'monthlyLimit': 1000,
        'color': 0xFF0B6E6E,
      },
      {
        'id': 'c3',
        'label': 'Online Only',
        'number': '9902663390811096',
        'expiry': monthEnd(1),
        'accountId': 'a1',
        'monthlyLimit': 300,
        'color': 0xFF7A2E4D,
        'isVirtual': true,
        'isFrozen': true,
        'allowsContactless': false,
        'allowsCash': false,
      },
    ],
    'payees': [
      for (final (id, name, bank, number, added, favourite) in const [
        ('p1', 'Mira Solberg', 'Fjord Bank', '30118842', -340, true),
        ('p2', 'Theo Okafor', 'VaultBank', '44021177', -212, true),
        ('p3', 'Cedar Lane Rentals', 'Union Mutual', '71540920', -401, false),
        ('p4', 'Lena Duarte', 'Marea Bank', '58203316', -96, false),
        ('p5', 'Bright Steps Nursery', 'Union Mutual', '71546618', -58, false),
        ('p6', 'Joss Whitfield', 'Fjord Bank', '30117265', 0, false),
      ])
        {
          'id': id,
          'name': name,
          'bank': bank,
          'number': number,
          'addedAt': at(added),
          'isFavourite': favourite,
        },
    ],
    'scheduled': [
      for (final (id, payee, amount, frequency, days, note, failed, paused)
          in const [
            ('s1', 'p3', 1450.0, 'monthly', 8, 'Rent', false, false),
            ('s2', 'p5', 85.0, 'weekly', 2, 'Nursery', false, false),
            ('s3', 'p4', 40.0, 'monthly', 16, 'Guitar lessons', false, true),
          ])
        {
          'id': id,
          'payeeId': payee,
          'accountId': 'a1',
          'amount': amount,
          'frequency': frequency,
          'day': DateTime(now.year, now.month, now.day + days).day,
          'nextDate': at(days),
          'note': note,
          'failedOn': failed ? at(-1) : null,
          'isPaused': paused,
        },
    ],
    'disputes': [
      {
        'id': 'd1',
        'transactionId': 'o1',
        'reason': 'notReceived',
        'openedAt': at(-6),
        'details': 'The jacket never arrived and the shop does not answer.',
        'isClosed': false,
      },
    ],
    'transactions': seedTransactions(now),
  };
}();

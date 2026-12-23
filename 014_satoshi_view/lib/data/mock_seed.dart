import 'dart:math';

import 'package:satoshi_view/core/core.dart';

import 'seed_coins.dart';

/// Type, coin, wallet, amount, days ago, note.
const _history = <(String, String, String, double, int, String)>[
  ('buy', 'BTC', 'w1', 0.02, 420, 'First coins'),
  ('buy', 'BTC', 'w1', 0.05, 360, ''),
  ('buy', 'ETH', 'w1', 0.8, 352, ''),
  ('buy', 'LYR', 'w1', 8, 341, 'Friend recommended it'),
  ('buy', 'PXL', 'w2', 1500, 322, 'Gaming hype'),
  ('buy', 'BTC', 'w1', 0.03, 298, ''),
  ('buy', 'KLP', 'w2', 1200, 270, ''),
  ('sell', 'PXL', 'w2', 1500, 214, 'Did not use it, sold it'),
  ('buy', 'ETH', 'w1', 0.6, 201, ''),
  ('reward', 'ETH', 'w2', 0.012, 160, 'Staking'),
  ('buy', 'QRZ', 'w1', 6, 143, ''),
  ('sell', 'LYR', 'w1', 3, 118, 'Took some profit'),
  ('reward', 'ETH', 'w2', 0.0118, 99, 'Staking'),
  ('spend', 'BTC', 'w2', 0.0042, 74, 'Flight to the coast'),
  ('buy', 'KLP', 'w2', 600, 52, ''),
  ('reward', 'ETH', 'w2', 0.0121, 38, 'Staking'),
  ('sell', 'BTC', 'w1', 0.012, 21, 'New laptop'),
  ('buy', 'EMB', 'w1', 18, 6, 'Small position'),
];

final MockSeed mockSeed = () {
  final now = DateTime.now();
  final coins = seedCoins();
  String at(int days, [int hour = 9]) =>
      DateTime(now.year, now.month, now.day - days, hour).toIso8601String();
  double price(String coin, int days) {
    final closes =
        coins.firstWhere((c) => c['id'] == coin)['closes'] as List<double>;
    return closes[max(0, closes.length - 1 - days)];
  }

  double fee(double value) => (value * 0.4).round() / 100;

  return <String, List<Json>>{
    'coins': coins,
    'wallets': const [
      {'id': 'w1', 'name': 'Harborex', 'kind': 'exchange'},
      {'id': 'w2', 'name': 'Phone wallet', 'kind': 'hot'},
      {'id': 'w3', 'name': 'Steel vault', 'kind': 'cold'},
    ],
    'transactions': [
      for (final (i, (type, coin, wallet, amount, days, note))
          in _history.indexed)
        {
          'id': 't$i',
          'type': type,
          'coinId': coin,
          'walletId': wallet,
          'amount': amount,
          'price': price(coin, days),
          'date': at(days),
          'fee': type == 'reward' ? 0 : fee(amount * price(coin, days)),
          'note': note,
        },
      // Regular purchases of the bitcoin savings plan.
      for (var n = 1; n <= 9; n++)
        {
          'id': 'p$n',
          'type': 'buy',
          'coinId': 'BTC',
          'walletId': 'w1',
          'amount': double.parse(
            (100 / price('BTC', 14 * n)).toStringAsFixed(8),
          ),
          'price': price('BTC', 14 * n),
          'date': at(14 * n, 8),
          'fee': 0.4,
          'note': '',
          'planId': 'dca1',
        },
      for (final (i, (coin, from, to, amount, network, days)) in const [
        ('BTC', 'w1', 'w2', 0.01, 0.00004, 290),
        ('ETH', 'w1', 'w2', 0.9, 0.0008, 190),
        ('BTC', 'w1', 'w3', 0.055, 0.00005, 86),
      ].indexed)
        {
          'id': 'm$i',
          'type': 'transfer',
          'coinId': coin,
          'walletId': from,
          'toWalletId': to,
          'amount': amount,
          'networkFee': network,
          'price': price(coin, days),
          'date': at(days, 12),
          'fee': 0,
          'note': to == 'w3' ? 'Off the exchange' : '',
        },
    ],
    'plans': [
      {
        'id': 'dca1',
        'coinId': 'BTC',
        'walletId': 'w1',
        'amount': 100,
        'frequency': 'biweekly',
        'start': at(126, 0),
        'nextDate': at(0, 0),
      },
      {
        'id': 'dca2',
        'coinId': 'ETH',
        'walletId': 'w1',
        'amount': 60,
        'frequency': 'monthly',
        'start': at(-9, 0),
        'nextDate': at(-9, 0),
      },
    ],
    'targets': const [
      {'id': 'BTC', 'percent': 55},
      {'id': 'ETH', 'percent': 30},
      {'id': 'LYR', 'percent': 10},
      {'id': 'KLP', 'percent': 5},
    ],
    'alerts': [
      {'id': 'al1', 'coinId': 'BTC', 'kind': 'above', 'target': 70000},
      {'id': 'al2', 'coinId': 'ETH', 'kind': 'below', 'target': 2800},
      {
        'id': 'al3',
        'coinId': 'LYR',
        'kind': 'above',
        'target': 135,
        'triggeredAt': at(2, 16),
      },
      {'id': 'al4', 'coinId': 'KLP', 'kind': 'move', 'target': 9},
    ],
  };
}();

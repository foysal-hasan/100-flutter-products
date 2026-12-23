import 'package:tickerly/core/core.dart';

import 'seed_market.dart';
import 'seed_news.dart';

/// Side, symbol, shares, days ago, note. Prices come from the history.
const _filled = <(String, String, int, int, String)>[
  ('buy', 'BRZE', 50, 170, 'Wind capacity doubles by next year.'),
  ('buy', 'FNCH', 30, 148, 'Small shops keep moving to cards.'),
  ('buy', 'LUMN', 40, 131, 'Hoped for a hit series.'),
  ('buy', 'MDLN', 12, 118, 'Bet on an early trial result.'),
  ('buy', 'NVLA', 25, 104, 'Teams rarely switch their planning tool.'),
  ('sell', 'LUMN', 40, 88, 'The story did not play out. Move on.'),
  ('buy', 'VOLT', 35, 80, 'Steady dividend.'),
  ('buy', 'GRDN', 12, 66, 'Security budgets do not shrink.'),
  ('sell', 'MDLN', 12, 58, 'The bet had no edge. Cut it.'),
  ('buy', 'ORCA', 40, 45, 'Cold storage is short everywhere.'),
  ('sell', 'GRDN', 5, 24, 'Trim after the contract news.'),
  ('sell', 'FNCH', 10, 13, 'Position was too large.'),
  ('buy', 'HRTH', 20, 5, 'Small starter position.'),
];

final MockSeed mockSeed = () {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  String daysAgo(int days, [int hour = 10]) => DateTime(
    today.year,
    today.month,
    today.day - days,
    hour,
  ).toIso8601String();
  final prices = {for (final c in companies) c.$1: c.$5};
  double near(String symbol, double ratio) =>
      (prices[symbol]! * ratio * 100).round() / 100;

  final stocks = seedStocks(today);

  /// Close on the last session that ended at least [days] days ago.
  double closeOn(String symbol, int days) {
    final day = DateTime(today.year, today.month, today.day - days);
    final stock = stocks.firstWhere((s) => s['id'] == symbol);
    final candle = (stock['candles'] as List<List<Object>>).lastWhere(
      (c) => !DateTime.parse(c.first as String).isAfter(day),
    );
    return candle[4] as double;
  }

  return <String, List<Json>>{
    'stocks': stocks,
    'orders': [
      for (final (i, (side, symbol, shares, days, note)) in _filled.indexed)
        {
          'id': 'o$i',
          'symbol': symbol,
          'side': side,
          'type': i.isEven ? 'market' : 'limit',
          'status': 'filled',
          'shares': shares,
          'triggerPrice': i.isEven ? null : closeOn(symbol, days),
          'price': closeOn(symbol, days),
          'placedAt': daysAgo(days),
          'closedAt': daysAgo(days, 11),
          'note': note,
        },
      {
        'id': 'p1',
        'symbol': 'QBIT',
        'side': 'buy',
        'type': 'limit',
        'status': 'open',
        'shares': 6,
        'triggerPrice': near('QBIT', 0.93),
        'placedAt': daysAgo(3),
        'note': 'Only at a better price.',
      },
      {
        'id': 'p2',
        'symbol': 'NVLA',
        'side': 'sell',
        'type': 'stop',
        'status': 'open',
        'shares': 25,
        'triggerPrice': near('NVLA', 0.88),
        'placedAt': daysAgo(9),
        'note': 'Protects the gain.',
      },
      {
        'id': 'c1',
        'symbol': 'STLR',
        'side': 'buy',
        'type': 'limit',
        'status': 'expired',
        'shares': 15,
        'triggerPrice': near('STLR', 0.9),
        'placedAt': daysAgo(18),
        'closedAt': daysAgo(18, 23),
        'expiresAt': daysAgo(18, 23),
      },
    ],
    'watchlists': [
      {
        'id': 'w1',
        'name': 'Watching',
        'symbols': ['NVLA', 'QBIT', 'ORCA', 'FNCH', 'BRZE', 'HRTH'],
      },
      {
        'id': 'w2',
        'name': 'Dividends',
        'symbols': ['VOLT', 'CEDR', 'AQUA', 'BRZE'],
      },
      {
        'id': 'w3',
        'name': 'Risky ideas',
        'symbols': ['QBIT', 'MDLN', 'KITE'],
      },
    ],
    'alerts': [
      {
        'id': 'a1',
        'symbol': 'GRDN',
        'price': near('GRDN', 1.05),
        'isAbove': true,
        'createdAt': daysAgo(6),
      },
      {
        'id': 'a2',
        'symbol': 'MDLN',
        'price': near('MDLN', 0.9),
        'isAbove': false,
        'createdAt': daysAgo(11),
      },
      {
        'id': 'a3',
        'symbol': 'ORCA',
        'price': near('ORCA', 0.99),
        'isAbove': true,
        'createdAt': daysAgo(20),
        'triggeredAt': daysAgo(2, 15),
      },
    ],
    'news': [
      for (final (i, (title, body, source, hours, symbols)) in newsSeed.indexed)
        {
          'id': 'n$i',
          'title': title,
          'body': body,
          'source': source,
          'date': now.subtract(Duration(hours: hours)).toIso8601String(),
          'symbols': symbols,
        },
    ],
  };
}();

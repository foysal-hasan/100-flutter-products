import 'dart:math';

import 'package:tickerly/core/core.dart';

/// Symbol, name, sector, description, current price, yearly drift, shares in
/// millions, earnings per share, quarterly dividend.
const companies = <(String, String, String, String, double, double, double, double, double)>[
  (
    'NVLA',
    'Novela Systems',
    'Technology',
    'Novela builds planning and documentation tools for product teams. Two thirds of revenue comes from yearly subscriptions.',
    182.4,
    0.34,
    410,
    5.1,
    0,
  ),
  (
    'BRZE',
    'Breezeway Energy',
    'Energy',
    'Breezeway runs offshore wind farms and stores their output in grid-scale batteries along the coast.',
    64.1,
    -0.08,
    620,
    3.9,
    0.48,
  ),
  (
    'HRTH',
    'Hearth & Co',
    'Consumer',
    'Hearth designs furniture and kitchenware and sells it directly through its own shops and app.',
    41.35,
    0.05,
    280,
    2.2,
    0.21,
  ),
  (
    'QBIT',
    'Qubit Foundry',
    'Technology',
    'Qubit makes specialist chips for research labs and is building its first volume plant.',
    318.2,
    0.52,
    95,
    -4.8,
    0,
  ),
  (
    'MDLN',
    'Medlane Bio',
    'Health',
    'Medlane develops antibody therapies. Its lead candidate is in a late-stage trial.',
    97.05,
    -0.22,
    150,
    -2.1,
    0,
  ),
  (
    'ORCA',
    'Orca Logistics',
    'Industrial',
    'Orca routes containers and operates cold storage in eleven ports.',
    73.8,
    0.16,
    340,
    4.6,
    0.55,
  ),
  (
    'PLMR',
    'Palmera Foods',
    'Consumer',
    'Palmera sells plant-based snacks and drinks in supermarkets across three regions.',
    28.15,
    -0.11,
    510,
    1.4,
    0.17,
  ),
  (
    'STLR',
    'Stellar Mobility',
    'Industrial',
    'Stellar builds electric delivery vans and the software that plans their routes.',
    156.9,
    0.27,
    205,
    2.9,
    0,
  ),
  (
    'LUMN',
    'Luminate Media',
    'Media',
    'Luminate produces series and podcasts and licenses them to streaming services.',
    52.6,
    -0.03,
    390,
    1.9,
    0,
  ),
  (
    'FNCH',
    'Finch Financial',
    'Finance',
    'Finch processes payments for small businesses and lends against their card sales.',
    119.3,
    0.19,
    275,
    6.4,
    0.72,
  ),
  (
    'AQUA',
    'Aquarelle Water',
    'Utilities',
    'Aquarelle operates desalination plants and smart water meters under long contracts.',
    35.45,
    0.07,
    720,
    2.3,
    0.39,
  ),
  (
    'GRDN',
    'Guardian Cyber',
    'Technology',
    'Guardian sells identity security to hospitals, banks and public offices.',
    204.7,
    0.41,
    160,
    3.3,
    0,
  ),
  (
    'CEDR',
    'Cedarline Homes',
    'Real estate',
    'Cedarline develops timber apartment buildings and rents most of them out.',
    46.9,
    -0.05,
    230,
    3.1,
    0.61,
  ),
  (
    'VOLT',
    'Voltaire Grid',
    'Utilities',
    'Voltaire owns regional power lines and earns a regulated return on them.',
    58.75,
    0.09,
    460,
    3.8,
    0.64,
  ),
  (
    'KITE',
    'Kitehill Airlines',
    'Travel',
    'Kitehill flies regional routes with a young fleet of quiet turboprops.',
    22.4,
    0.13,
    305,
    1.1,
    0,
  ),
  (
    'MOSS',
    'Mossbank Materials',
    'Materials',
    'Mossbank recycles construction waste into insulation and low-carbon cement.',
    88.2,
    0.23,
    125,
    4.2,
    0.35,
  ),
];

const _sessions = 250;

/// The last [_sessions] weekdays, oldest first, ending today or on Friday.
List<DateTime> _days(DateTime today) {
  final days = <DateTime>[];
  for (var i = 0; days.length < _sessions; i++) {
    final day = DateTime(today.year, today.month, today.day - i);
    if (day.weekday <= DateTime.friday) days.add(day);
  }
  return days.reversed.toList();
}

double _round(double value) => (value * 100).round() / 100;

List<Json> seedStocks(DateTime today) {
  final days = _days(today);
  return [
    for (final (
          i,
          (symbol, name, sector, about, price, drift, shares, eps, dividend),
        )
        in companies.indexed)
      {
        'id': symbol,
        'name': name,
        'sector': sector,
        'about': about,
        'sharesOutstanding': shares,
        'earningsPerShare': eps,
        'candles': _candles(days, price, drift, i),
        'dividends': [
          if (dividend > 0)
            for (var q = 0; q < 4; q++)
              {
                'exDate': days[_sessions - 1 - (12 + i * 3 + q * 62) % 248]
                    .toIso8601String(),
                'amount': dividend,
              },
        ],
      },
  ];
}

/// Random walk that ends exactly at [last].
List<List<Object>> _candles(
  List<DateTime> days,
  double last,
  double drift,
  int seed,
) {
  final random = Random(seed * 31 + 11);
  final swing = 0.018 + (seed % 5) * 0.004;
  var value = last / (1 + drift);
  final closes = <double>[];
  for (var i = 0; i < _sessions; i++) {
    value *= 1 + drift / _sessions + (random.nextDouble() - 0.5) * swing * 1.6;
    closes.add(value);
  }
  // Bend the walk so today matches the listed price.
  final correction = last / closes.last;
  for (var i = 0; i < _sessions; i++) {
    closes[i] *= 1 + (correction - 1) * (i + 1) / _sessions;
  }
  return [
    for (var i = 0; i < _sessions; i++)
      () {
        final close = closes[i];
        final open = i == 0
            ? close
            : closes[i - 1] * (1 + (random.nextDouble() - 0.5) * swing * 0.4);
        final high = max(open, close) * (1 + random.nextDouble() * swing * 0.5);
        final low = min(open, close) * (1 - random.nextDouble() * swing * 0.5);
        final volume = 900000 + random.nextInt(2600000) + (seed % 4) * 700000;
        return <Object>[
          days[i].toIso8601String(),
          _round(open),
          _round(high),
          _round(low),
          _round(close),
          volume,
        ];
      }(),
  ];
}

import 'dart:math' as math;

import 'package:currencygo/core/core.dart';

const _rows = <(String, String, String, String, double, int, String)>[
  (
    'USD',
    'US Dollar',
    r'$',
    'United States',
    1,
    2,
    '15 to 20% in restaurants, \$1 to 2 per drink at a bar.',
  ),
  (
    'EUR',
    'Euro',
    '€',
    'Eurozone',
    0.92,
    2,
    'Round up or leave 5 to 10% for good service.',
  ),
  (
    'GBP',
    'British Pound',
    '£',
    'United Kingdom',
    0.79,
    2,
    '10 to 12.5% if service is not already on the bill.',
  ),
  (
    'JPY',
    'Japanese Yen',
    '¥',
    'Japan',
    149.5,
    0,
    'Do not tip. It can cause confusion or offence.',
  ),
  (
    'THB',
    'Thai Baht',
    'B',
    'Thailand',
    35.2,
    2,
    'Leave small change, or 10% in nicer restaurants.',
  ),
  (
    'BDT',
    'Bangladeshi Taka',
    'Tk',
    'Bangladesh',
    119.6,
    2,
    '5 to 10% in restaurants is appreciated.',
  ),
  (
    'INR',
    'Indian Rupee',
    'Rs',
    'India',
    84.1,
    2,
    'About 10% unless a service charge is added.',
  ),
  (
    'AUD',
    'Australian Dollar',
    r'A$',
    'Australia',
    1.52,
    2,
    'Not expected. Round up for great service.',
  ),
  (
    'CAD',
    'Canadian Dollar',
    r'C$',
    'Canada',
    1.37,
    2,
    '15 to 20% in restaurants and taxis.',
  ),
  (
    'CHF',
    'Swiss Franc',
    'Fr',
    'Switzerland',
    0.88,
    2,
    'Included by law. Rounding up is polite.',
  ),
  (
    'SGD',
    'Singapore Dollar',
    r'S$',
    'Singapore',
    1.34,
    2,
    'Not customary; a 10% service charge is common.',
  ),
  (
    'TRY',
    'Turkish Lira',
    'TL',
    'Turkey',
    34.3,
    2,
    '5 to 10% in cash in restaurants.',
  ),
  (
    'KRW',
    'South Korean Won',
    'W',
    'South Korea',
    1388,
    0,
    'Not expected anywhere.',
  ),
  (
    'VND',
    'Vietnamese Dong',
    'd',
    'Vietnam',
    25380,
    0,
    'Not expected; small notes for guides are kind.',
  ),
  (
    'MXN',
    'Mexican Peso',
    r'M$',
    'Mexico',
    20.3,
    2,
    '10 to 15% in restaurants.',
  ),
  (
    'BRL',
    'Brazilian Real',
    r'R$',
    'Brazil',
    5.78,
    2,
    'A 10% service charge is usually included.',
  ),
  (
    'SEK',
    'Swedish Krona',
    'kr',
    'Sweden',
    10.9,
    2,
    'Round up the bill if you are happy.',
  ),
  (
    'NOK',
    'Norwegian Krone',
    'kr',
    'Norway',
    11.1,
    2,
    'Round up or leave 5 to 10%.',
  ),
  (
    'ZAR',
    'South African Rand',
    'R',
    'South Africa',
    18.1,
    2,
    '10 to 15% in restaurants, R5 for parking guards.',
  ),
  ('NZD', 'New Zealand Dollar', r'N$', 'New Zealand', 1.7, 2, 'Not expected.'),
];

const _favourites = {'USD', 'EUR', 'GBP', 'JPY', 'KRW', 'THB'};

/// Ninety days of plausible movement ending at [rate].
List<double> _history(String code, double rate) {
  if (code == 'USD') return List.filled(90, rate);
  final phase = code.codeUnits.fold<int>(0, (sum, c) => sum * 3 + c) % 97;
  double wave(int day) =>
      0.016 * math.sin((day + phase) / 11) +
      0.007 * math.sin((day * 2 + phase) / 5) +
      0.003 * math.cos(day * phase / 7) -
      0.0003 * (phase % 5 - 2) * day;
  final end = wave(0);
  return [for (var day = 89; day >= 0; day--) rate * (1 + wave(day) - end)];
}

final List<Json> currencySeed = [
  for (final (code, name, symbol, region, rate, decimals, tipping) in _rows)
    {
      'id': code,
      'name': name,
      'symbol': symbol,
      'region': region,
      'decimals': decimals,
      'tipping': tipping,
      'favourite': _favourites.contains(code),
      'history': _history(code, rate),
    },
];

double seedRate(String code) => _rows.firstWhere((r) => r.$1 == code).$5;

import 'dart:math';

import 'package:satoshi_view/core/core.dart';

/// Symbol, name, colour, category, supply, cap, price, yearly drift, about.
/// Bitcoin and Ethereum aside, all coins are invented.
const _coins = <(String, String, int, String, double, double?, double, double, String)>[
  (
    'BTC',
    'Bitcoin',
    0xFFF7931A,
    'Money',
    19.9e6,
    21e6,
    64210,
    0.46,
    'The first decentralised currency. New coins become rarer every four years until 21 million exist.',
  ),
  (
    'ETH',
    'Ethereum',
    0xFF627EEA,
    'Platform',
    120e6,
    null,
    3142,
    0.31,
    'A network for programs that run without an operator. Most tokens and lending apps live here.',
  ),
  (
    'AVR',
    'Averon',
    0xFFE84142,
    'Platform',
    410e6,
    720e6,
    34.2,
    -0.12,
    'A platform that splits work across subnets to keep fees low.',
  ),
  (
    'LYR',
    'Lyra Chain',
    0xFF14B8A6,
    'Platform',
    900e6,
    null,
    142.6,
    0.58,
    'Built for speed: blocks arrive every half second on powerful validators.',
  ),
  (
    'NOV',
    'Novacoin',
    0xFF8B5CF6,
    'Finance',
    2.1e9,
    2.5e9,
    7.42,
    0.12,
    'Collateral and voting token of a lending protocol.',
  ),
  (
    'KLP',
    'Kelp',
    0xFF16A34A,
    'Finance',
    5.6e9,
    10e9,
    0.6235,
    0.21,
    'Rewards people who provide liquidity to its exchange.',
  ),
  (
    'MSA',
    'Mesa',
    0xFFB45309,
    'Storage',
    780e6,
    1e9,
    18.55,
    -0.19,
    'Pays people who rent out unused disk space.',
  ),
  (
    'PXL',
    'Pixelverse',
    0xFFEC4899,
    'Gaming',
    9.3e9,
    null,
    0.4125,
    -0.37,
    'Currency of a group of online games and their item market.',
  ),
  (
    'QRZ',
    'Quartz',
    0xFF0EA5E9,
    'Data',
    310e6,
    1e9,
    88.3,
    0.27,
    'Delivers prices and weather data to contracts on other chains.',
  ),
  (
    'TND',
    'Tundra',
    0xFF64748B,
    'Money',
    1.4e9,
    2e9,
    5.21,
    0.04,
    'Private payments with small, fixed fees.',
  ),
  (
    'EMB',
    'Ember',
    0xFFDC5A2B,
    'Finance',
    640e6,
    800e6,
    12.9,
    0.38,
    'Runs an exchange for perpetual contracts and burns part of the fees.',
  ),
  (
    'FJD',
    'Fjord',
    0xFF3B82A0,
    'Storage',
    1.9e9,
    4e9,
    2.76,
    0.16,
    'Keeps backups of public archives for at least two hundred years.',
  ),
];

List<Json> seedCoins() => [
  for (final (
        i,
        (symbol, name, color, category, supply, cap, price, drift, about),
      )
      in _coins.indexed)
    {
      'id': symbol,
      'name': name,
      'color': color,
      'category': category,
      'supply': supply,
      'maxSupply': cap,
      'about': about,
      'closes': _walk(price, drift, i),
    },
];

/// A year of daily closes that ends exactly at [price].
List<double> _walk(double price, double drift, int seed) {
  const days = 366;
  final random = Random(seed * 17 + 5);
  final swing = 0.034 + (seed % 4) * 0.009;
  var value = 1.0;
  final path = [
    for (var i = 0; i < days; i++)
      value *= 1 + drift / days + (random.nextDouble() - 0.5) * swing,
  ];
  // Tilt the path so its yearly change matches the drift.
  final wanted = 1 + drift;
  final actual = path.last / path.first;
  final digits = price < 10 ? 6 : 2;
  return [
    for (var i = 0; i < days; i++)
      double.parse(
        (price / path.last * path[i] * pow(actual / wanted, 1 - i / (days - 1)))
            .toStringAsFixed(digits),
      ),
  ];
}

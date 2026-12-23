import 'package:currencygo/core/core.dart';

import 'seed_currencies.dart';
import 'seed_spends.dart';

Json _trip(
  String id,
  String name,
  String code,
  int start,
  int end,
  double budget,
  int people,
) => {
  'id': id,
  'name': name,
  'code': code,
  'start': dayFromNow(start).toIso8601String(),
  'end': dayFromNow(end).toIso8601String(),
  'budgetUsd': budget,
  'travellers': people,
};

Json _cash(
  String id,
  String trip,
  String code,
  double amount,
  double usd,
  String source,
  int day,
) => {
  'id': id,
  'tripId': trip,
  'code': code,
  'amount': amount,
  'usd': usd,
  'source': source,
  'date': dayFromNow(day, 10).toIso8601String(),
};

Json _alert(
  String id,
  String from,
  String to,
  double target,
  int day, {
  bool above = true,
  bool paused = false,
}) => {
  'id': id,
  'from': from,
  'to': to,
  'above': above,
  'target': target,
  'created': dayFromNow(day, 9).toIso8601String(),
  'paused': paused,
};

Json _saved(
  String id,
  String from,
  String to,
  double amount,
  double factor,
  int day,
  String note,
) => {
  'id': id,
  'from': from,
  'to': to,
  'amount': amount,
  'result': amount / seedRate(from) * seedRate(to) * factor,
  'date': dayFromNow(day, 12).toIso8601String(),
  'note': note,
};

final MockSeed mockSeed = {
  'currencies': currencySeed,
  'payment_options': [
    {
      'id': 'nomad',
      'name': 'Nomad debit',
      'kind': 'card',
      'feePercent': 0,
      'markupPercent': 0.4,
      'fixedUsd': 0,
    },
    {
      'id': 'bank',
      'name': 'Everyday credit',
      'kind': 'card',
      'feePercent': 3,
      'markupPercent': 0,
      'fixedUsd': 0,
    },
    {
      'id': 'atm',
      'name': 'ATM withdrawal',
      'kind': 'atm',
      'feePercent': 0,
      'markupPercent': 0.4,
      'fixedUsd': 3.5,
    },
    {
      'id': 'desk',
      'name': 'Airport exchange desk',
      'kind': 'cashDesk',
      'feePercent': 0,
      'markupPercent': 9.5,
      'fixedUsd': 5,
    },
    {
      'id': 'city',
      'name': 'City exchange shop',
      'kind': 'cashDesk',
      'feePercent': 0,
      'markupPercent': 2.2,
      'fixedUsd': 0,
    },
  ],
  'conversions': [
    _saved('v1', 'JPY', 'USD', 28600, 1.006, -2, 'Ryokan quote'),
    _saved('v2', 'USD', 'EUR', 1200, 0.985, -9, 'Rent deposit'),
    _saved('v3', 'KRW', 'USD', 189000, 1.012, -15, 'Flight Seoul to Busan'),
    _saved('v4', 'GBP', 'USD', 85, 1.004, -24, 'Theatre tickets'),
  ],
  'alerts': [
    _alert('a1', 'USD', 'JPY', 149, -12),
    _alert('a2', 'USD', 'EUR', 0.94, -20),
    _alert('a3', 'GBP', 'USD', 1.25, -6, above: false),
    _alert('a4', 'USD', 'KRW', 1420, -30, paused: true),
  ],
  'trips': [
    _trip('japan', 'Japan in winter', 'JPY', -5, 6, 2400, 2),
    _trip('seoul', 'Seoul weekend', 'KRW', 41, 44, 700, 1),
    _trip('lisbon', 'Lisbon and Porto', 'EUR', -96, -88, 1500, 2),
  ],
  'cash_top_ups': [
    _cash('c1', 'japan', 'JPY', 30000, 205.1, 'City exchange shop', -5),
    _cash('c2', 'japan', 'JPY', 20000, 137.81, 'ATM withdrawal', -2),
    _cash('c3', 'lisbon', 'EUR', 150, 166.6, 'ATM withdrawal', -96),
  ],
  'spends': spendSeed,
};

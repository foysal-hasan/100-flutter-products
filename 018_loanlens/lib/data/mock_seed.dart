import 'package:loanlens/core/core.dart';

/// Saved offers plus five loans with a year of payments, relative to today.
final MockSeed mockSeed = _build(DateTime.now());

MockSeed _build(DateTime now) {
  final payments = <Json>[];

  /// [paid] instalments were made; the next one is due in [dueIn] days.
  Json debt(
    String id,
    String name,
    String lender,
    String kind, {
    required double original,
    required double opening,
    required double rate,
    required double payment,
    required int paid,
    required int dueIn,
    List<(int, double)> extras = const [],
    (int, double)? rateChange,
  }) {
    final next = DateTime(now.year, now.month, now.day + dueIn);
    // Days after the 28th would shift in short months.
    final day = next.day > 28 ? 28 : next.day;
    DateTime due(int monthsBefore) =>
        DateTime(next.year, next.month - monthsBefore, day);
    for (var i = paid; i > 0; i--) {
      payments.add({
        'id': '$id-$i',
        'debtId': id,
        'amount': payment,
        'date': due(i).toIso8601String(),
        'isExtra': false,
      });
    }
    for (final (i, (monthsBefore, amount)) in extras.indexed) {
      payments.add({
        'id': '$id-extra$i',
        'debtId': id,
        'amount': amount,
        'date': due(
          monthsBefore,
        ).add(const Duration(days: 6)).toIso8601String(),
        'isExtra': true,
      });
    }
    return {
      'id': id,
      'name': name,
      'lender': lender,
      'kind': kind,
      'openingBalance': opening,
      'annualRate': rate,
      'payment': payment,
      'firstDue': due(paid).toIso8601String(),
      'original': original,
      'rateChanges': [
        if (rateChange != null)
          {
            'from': due(rateChange.$1).toIso8601String(),
            'annualRate': rateChange.$2,
          },
      ],
    };
  }

  final debts = [
    debt(
      'd1',
      'Terrace house',
      'Harbour Bank',
      'home',
      original: 238000,
      opening: 214600,
      rate: 5.1,
      payment: 1420,
      paid: 12,
      dueIn: 8,
      extras: [(9, 1500), (3, 1000)],
      rateChange: (5, 5.4),
    ),
    debt(
      'd2',
      'Family car',
      'City Credit',
      'car',
      original: 24500,
      opening: 17900,
      rate: 6.9,
      payment: 485,
      paid: 12,
      dueIn: 3,
      extras: [(4, 300)],
    ),
    debt(
      'd3',
      'Degree loan',
      'Fernway Education',
      'student',
      original: 31000,
      opening: 22800,
      rate: 4.2,
      payment: 310,
      paid: 12,
      dueIn: 15,
    ),
    debt(
      'd4',
      'Kitchen',
      'Lantern Finance',
      'personal',
      original: 12000,
      opening: 6900,
      rate: 8.4,
      payment: 345,
      paid: 11,
      dueIn: -2,
    ),
    debt(
      'd5',
      'Everyday card',
      'Kitebridge Card',
      'card',
      original: 4200,
      opening: 4200,
      rate: 19.9,
      payment: 160,
      paid: 7,
      dueIn: 11,
      extras: [(2, 250)],
    ),
  ];

  return {
    'loans': [
      _loan(1, 'Harbour Bank home', 240000, 5.4, 300, fee: 950),
      _loan(2, 'Fernway home', 240000, 5.1, 360, fee: 2400),
      _loan(3, 'Openfield tracker', 240000, 4.9, 300, fee: 6200),
      _loan(4, 'City Credit car', 26000, 6.9, 60, fee: 150),
      _loan(5, 'Dealer finance car', 26000, 4.5, 48, balloon: 8000),
      _loan(6, 'Kitchen renovation', 18000, 8.2, 48, fee: 90),
      _loan(7, 'Studio equipment', 9500, 7.4, 24),
      _loan(8, 'Masters degree', 42000, 5.8, 120, interestOnly: 24),
      _loan(9, 'Solar panels', 14500, 3.9, 84, fee: 200),
      _loan(10, 'Campervan', 38000, 7.1, 96, fee: 350),
      _loan(11, 'Debt consolidation', 12000, 9.6, 36, fee: 240),
    ],
    'debts': debts,
    'payments': payments,
  };
}

Json _loan(
  int n,
  String name,
  double principal,
  double rate,
  int months, {
  double fee = 0,
  int interestOnly = 0,
  double balloon = 0,
}) => {
  'id': 'l$n',
  'name': name,
  'principal': principal,
  'annualRate': rate,
  'months': months,
  'fee': fee,
  'interestOnlyMonths': interestOnly,
  'finalPayment': balloon,
};

import 'package:loanlens/core/core.dart';

import '../domain/debt.dart';
import '../domain/loan.dart';

double _number(Object? value) => (value! as num).toDouble();

Loan loanFromJson(Json json) => Loan(
  id: json['id'] as String,
  name: json['name'] as String,
  principal: _number(json['principal']),
  annualRate: _number(json['annualRate']),
  months: json['months'] as int,
  fee: _number(json['fee'] ?? 0),
  interestOnlyMonths: json['interestOnlyMonths'] as int? ?? 0,
  finalPayment: _number(json['finalPayment'] ?? 0),
);

Json loanToJson(Loan l) => {
  'id': l.id,
  'name': l.name,
  'principal': l.principal,
  'annualRate': l.annualRate,
  'months': l.months,
  'fee': l.fee,
  'interestOnlyMonths': l.interestOnlyMonths,
  'finalPayment': l.finalPayment,
};

RestRepository<Loan> loanRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/loans',
  fromJson: loanFromJson,
  toJson: loanToJson,
);

RestRepository<Debt> debtRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/debts',
  fromJson: (json) => Debt(
    id: json['id'] as String,
    name: json['name'] as String,
    lender: json['lender'] as String,
    kind: DebtKind.values.byName(json['kind'] as String),
    openingBalance: _number(json['openingBalance']),
    annualRate: _number(json['annualRate']),
    payment: _number(json['payment']),
    firstDue: DateTime.parse(json['firstDue'] as String),
    original: (json['original'] as num?)?.toDouble(),
    rateChanges: [
      for (final change
          in (json['rateChanges'] as List<dynamic>? ?? const <dynamic>[])
              .cast<Json>())
        RateChange(
          DateTime.parse(change['from'] as String),
          _number(change['annualRate']),
        ),
    ],
  ),
  toJson: (d) => {
    'id': d.id,
    'name': d.name,
    'lender': d.lender,
    'kind': d.kind.name,
    'openingBalance': d.openingBalance,
    'annualRate': d.annualRate,
    'payment': d.payment,
    'firstDue': d.firstDue.toIso8601String(),
    'original': d.original,
    'rateChanges': [
      for (final c in d.rateChanges)
        {'from': c.from.toIso8601String(), 'annualRate': c.annualRate},
    ],
  },
);

RestRepository<DebtPayment> paymentRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/payments',
  fromJson: (json) => DebtPayment(
    id: json['id'] as String,
    debtId: json['debtId'] as String,
    amount: _number(json['amount']),
    date: DateTime.parse(json['date'] as String),
    isExtra: json['isExtra'] as bool,
  ),
  toJson: (p) => {
    'id': p.id,
    'debtId': p.debtId,
    'amount': p.amount,
    'date': p.date.toIso8601String(),
    'isExtra': p.isExtra,
  },
);

import 'package:currencygo/core/core.dart';

import '../domain/alert.dart';
import '../domain/currency.dart';
import '../domain/payment.dart';
import '../domain/trip.dart';

double _double(Object? v) => (v as num).toDouble();
DateTime _date(Object? v) => DateTime.parse(v as String);

RestRepository<Currency> currencyRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/currencies',
  fromJson: (json) => Currency(
    id: json['id'] as String,
    name: json['name'] as String,
    symbol: json['symbol'] as String,
    region: json['region'] as String,
    decimals: json['decimals'] as int,
    tipping: json['tipping'] as String,
    history: [for (final v in json['history'] as List<dynamic>) _double(v)],
    favourite: json['favourite'] as bool,
  ),
  toJson: (c) => {
    'id': c.id,
    'name': c.name,
    'symbol': c.symbol,
    'region': c.region,
    'decimals': c.decimals,
    'tipping': c.tipping,
    'history': c.history,
    'favourite': c.favourite,
  },
);

RestRepository<PaymentOption> paymentRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/payment_options',
      fromJson: (json) => PaymentOption(
        id: json['id'] as String,
        name: json['name'] as String,
        kind: PaymentKind.values.byName(json['kind'] as String),
        feePercent: _double(json['feePercent']),
        markupPercent: _double(json['markupPercent']),
        fixedUsd: _double(json['fixedUsd']),
      ),
      toJson: (p) => {
        'id': p.id,
        'name': p.name,
        'kind': p.kind.name,
        'feePercent': p.feePercent,
        'markupPercent': p.markupPercent,
        'fixedUsd': p.fixedUsd,
      },
    );

RestRepository<SavedConversion> conversionRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/conversions',
      fromJson: (json) => SavedConversion(
        id: json['id'] as String,
        from: json['from'] as String,
        to: json['to'] as String,
        amount: _double(json['amount']),
        result: _double(json['result']),
        date: _date(json['date']),
        note: json['note'] as String,
      ),
      toJson: (c) => {
        'id': c.id,
        'from': c.from,
        'to': c.to,
        'amount': c.amount,
        'result': c.result,
        'date': c.date.toIso8601String(),
        'note': c.note,
      },
    );

RestRepository<RateAlert> alertRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/alerts',
  fromJson: (json) => RateAlert(
    id: json['id'] as String,
    from: json['from'] as String,
    to: json['to'] as String,
    above: json['above'] as bool,
    target: _double(json['target']),
    created: _date(json['created']),
    paused: json['paused'] as bool,
  ),
  toJson: (a) => {
    'id': a.id,
    'from': a.from,
    'to': a.to,
    'above': a.above,
    'target': a.target,
    'created': a.created.toIso8601String(),
    'paused': a.paused,
  },
);

RestRepository<Trip> tripRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/trips',
  fromJson: (json) => Trip(
    id: json['id'] as String,
    name: json['name'] as String,
    code: json['code'] as String,
    start: _date(json['start']),
    end: _date(json['end']),
    budgetUsd: _double(json['budgetUsd']),
    travellers: json['travellers'] as int,
  ),
  toJson: (t) => {
    'id': t.id,
    'name': t.name,
    'code': t.code,
    'start': t.start.toIso8601String(),
    'end': t.end.toIso8601String(),
    'budgetUsd': t.budgetUsd,
    'travellers': t.travellers,
  },
);

RestRepository<Spend> spendRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/spends',
  fromJson: (json) => Spend(
    id: json['id'] as String,
    tripId: json['tripId'] as String,
    title: json['title'] as String,
    amount: _double(json['amount']),
    code: json['code'] as String,
    usd: _double(json['usd']),
    category: SpendCategory.values.byName(json['category'] as String),
    date: _date(json['date']),
    paidWith: json['paidWith'] as String,
    note: json['note'] as String,
  ),
  toJson: (s) => {
    'id': s.id,
    'tripId': s.tripId,
    'title': s.title,
    'amount': s.amount,
    'code': s.code,
    'usd': s.usd,
    'category': s.category.name,
    'date': s.date.toIso8601String(),
    'paidWith': s.paidWith,
    'note': s.note,
  },
);

RestRepository<CashTopUp> cashRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/cash_top_ups',
  fromJson: (json) => CashTopUp(
    id: json['id'] as String,
    tripId: json['tripId'] as String,
    code: json['code'] as String,
    amount: _double(json['amount']),
    usd: _double(json['usd']),
    source: json['source'] as String,
    date: _date(json['date']),
  ),
  toJson: (c) => {
    'id': c.id,
    'tripId': c.tripId,
    'code': c.code,
    'amount': c.amount,
    'usd': c.usd,
    'source': c.source,
    'date': c.date.toIso8601String(),
  },
);

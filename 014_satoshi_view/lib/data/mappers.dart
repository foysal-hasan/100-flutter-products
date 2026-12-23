import 'package:satoshi_view/core/core.dart';

import '../domain/coin.dart';
import '../domain/plan.dart';
import '../domain/price_alert.dart';
import '../domain/rebalance.dart';
import '../domain/transaction.dart';

double _double(Object? value) => (value as num?)?.toDouble() ?? 0;
DateTime _date(Object? value) => DateTime.parse(value! as String);

Coin coinFromJson(Json json) => Coin(
  id: json['id'] as String,
  name: json['name'] as String,
  color: json['color'] as int,
  category: json['category'] as String,
  about: json['about'] as String,
  supply: _double(json['supply']),
  maxSupply: (json['maxSupply'] as num?)?.toDouble(),
  closes: [for (final c in json['closes'] as List<dynamic>) _double(c)],
);

Json coinToJson(Coin c) => {
  'id': c.id,
  'name': c.name,
  'color': c.color,
  'category': c.category,
  'about': c.about,
  'supply': c.supply,
  'maxSupply': c.maxSupply,
  'closes': c.closes,
};

CoinTx txFromJson(Json json) => CoinTx(
  id: json['id'] as String,
  type: TxType.values.byName(json['type'] as String),
  coinId: json['coinId'] as String,
  walletId: json['walletId'] as String,
  amount: _double(json['amount']),
  price: _double(json['price']),
  date: _date(json['date']),
  fee: _double(json['fee']),
  toWalletId: json['toWalletId'] as String?,
  networkFee: _double(json['networkFee']),
  note: json['note'] as String? ?? '',
  planId: json['planId'] as String?,
);

Json txToJson(CoinTx t) => {
  'id': t.id,
  'type': t.type.name,
  'coinId': t.coinId,
  'walletId': t.walletId,
  'amount': t.amount,
  'price': t.price,
  'date': t.date.toIso8601String(),
  'fee': t.fee,
  'toWalletId': t.toWalletId,
  'networkFee': t.networkFee,
  'note': t.note,
  'planId': t.planId,
};

CoinWallet walletFromJson(Json json) => CoinWallet(
  id: json['id'] as String,
  name: json['name'] as String,
  kind: WalletKind.values.byName(json['kind'] as String),
);

Json walletToJson(CoinWallet w) => {
  'id': w.id,
  'name': w.name,
  'kind': w.kind.name,
};

SavingsPlan planFromJson(Json json) => SavingsPlan(
  id: json['id'] as String,
  coinId: json['coinId'] as String,
  walletId: json['walletId'] as String,
  amount: _double(json['amount']),
  frequency: PlanFrequency.values.byName(json['frequency'] as String),
  start: _date(json['start']),
  nextDate: _date(json['nextDate']),
  isPaused: json['isPaused'] as bool? ?? false,
);

Json planToJson(SavingsPlan p) => {
  'id': p.id,
  'coinId': p.coinId,
  'walletId': p.walletId,
  'amount': p.amount,
  'frequency': p.frequency.name,
  'start': p.start.toIso8601String(),
  'nextDate': p.nextDate.toIso8601String(),
  'isPaused': p.isPaused,
};

Target targetFromJson(Json json) =>
    Target(id: json['id'] as String, percent: (json['percent'] as num).toInt());

Json targetToJson(Target t) => {'id': t.id, 'percent': t.percent};

PriceAlert alertFromJson(Json json) => PriceAlert(
  id: json['id'] as String,
  coinId: json['coinId'] as String,
  kind: AlertKind.values.byName(json['kind'] as String),
  target: _double(json['target']),
  isEnabled: json['isEnabled'] as bool? ?? true,
  triggeredAt: json['triggeredAt'] == null ? null : _date(json['triggeredAt']),
);

Json alertToJson(PriceAlert a) => {
  'id': a.id,
  'coinId': a.coinId,
  'kind': a.kind.name,
  'target': a.target,
  'isEnabled': a.isEnabled,
  'triggeredAt': a.triggeredAt?.toIso8601String(),
};

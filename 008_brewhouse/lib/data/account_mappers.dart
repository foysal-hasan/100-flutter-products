import 'package:brewhouse/core/core.dart';

import '../domain/coffee_pass.dart';
import '../domain/gift.dart';
import '../domain/pickup_order.dart';
import '../domain/wallet.dart';
import 'menu_mappers.dart';

DateTime _date(Object? value) => DateTime.parse(value! as String);
DateTime? _dateOrNull(Object? value) => value == null ? null : _date(value);

RestRepository<PickupOrder> orderRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/orders',
  fromJson: (j) => PickupOrder(
    id: j['id'] as String,
    code: j['code'] as String,
    lines: [
      for (final l in (j['lines'] as List<dynamic>).cast<Json>())
        OrderLine(
          itemId: l['itemId'] as String,
          name: l['name'] as String,
          summary: l['summary'] as String,
          isDrink: l['isDrink'] as bool,
          config: configFromJson(l['config'] as Json),
          quantity: l['quantity'] as int,
          total: l['total'] as int,
          caffeine: l['caffeine'] as int,
        ),
    ],
    subtotal: j['subtotal'] as int,
    rewardDiscount: j['rewardDiscount'] as int,
    passDiscount: j['passDiscount'] as int,
    payment: PaymentMethod.values.byName(j['payment'] as String),
    storeId: j['storeId'] as String,
    storeName: j['storeName'] as String,
    placedAt: _date(j['placedAt']),
    pickupAt: _date(j['pickupAt']),
    prepMinutes: j['prepMinutes'] as int,
    collectedAt: _dateOrNull(j['collectedAt']),
    cancelledAt: _dateOrNull(j['cancelledAt']),
  ),
  toJson: (o) => {
    'id': o.id,
    'code': o.code,
    'lines': [
      for (final l in o.lines)
        {
          'itemId': l.itemId,
          'name': l.name,
          'summary': l.summary,
          'isDrink': l.isDrink,
          'config': configToJson(l.config),
          'quantity': l.quantity,
          'total': l.total,
          'caffeine': l.caffeine,
        },
    ],
    'subtotal': o.subtotal,
    'rewardDiscount': o.rewardDiscount,
    'passDiscount': o.passDiscount,
    'payment': o.payment.name,
    'storeId': o.storeId,
    'storeName': o.storeName,
    'placedAt': o.placedAt.toIso8601String(),
    'pickupAt': o.pickupAt.toIso8601String(),
    'prepMinutes': o.prepMinutes,
    'collectedAt': o.collectedAt?.toIso8601String(),
    'cancelledAt': o.cancelledAt?.toIso8601String(),
  },
);

RestRepository<WalletEntry> walletRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/wallet',
  fromJson: (j) => WalletEntry(
    id: j['id'] as String,
    kind: WalletKind.values.byName(j['kind'] as String),
    amount: j['amount'] as int,
    at: _date(j['at']),
    detail: j['detail'] as String,
    orderId: j['orderId'] as String?,
  ),
  toJson: (e) => {
    'id': e.id,
    'kind': e.kind.name,
    'amount': e.amount,
    'at': e.at.toIso8601String(),
    'detail': e.detail,
    'orderId': e.orderId,
  },
);

RestRepository<Gift> giftRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/gifts',
  fromJson: (j) => Gift(
    id: j['id'] as String,
    code: j['code'] as String,
    amount: j['amount'] as int,
    person: j['person'] as String,
    message: j['message'] as String,
    createdAt: _date(j['createdAt']),
    isIncoming: j['isIncoming'] as bool,
    redeemedAt: _dateOrNull(j['redeemedAt']),
  ),
  toJson: (g) => {
    'id': g.id,
    'code': g.code,
    'amount': g.amount,
    'person': g.person,
    'message': g.message,
    'createdAt': g.createdAt.toIso8601String(),
    'isIncoming': g.isIncoming,
    'redeemedAt': g.redeemedAt?.toIso8601String(),
  },
);

RestRepository<CoffeePass> passRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/passes',
  fromJson: (j) => CoffeePass(
    id: j['id'] as String,
    plan: PassPlan.values.byName(j['plan'] as String),
    startsAt: _date(j['startsAt']),
  ),
  toJson: (p) => {
    'id': p.id,
    'plan': p.plan.name,
    'startsAt': p.startsAt.toIso8601String(),
  },
);

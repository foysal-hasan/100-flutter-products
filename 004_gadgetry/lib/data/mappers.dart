import 'package:gadgetry/core/core.dart';

import '../domain/address.dart';
import '../domain/cart.dart';
import '../domain/claim.dart';
import '../domain/device.dart';
import '../domain/gadget.dart';
import '../domain/order.dart';
import '../domain/trade_in.dart';

DateTime _at(Object? value) => DateTime.parse(value as String);

DateTime? _maybeAt(Object? value) => value == null ? null : _at(value);

double _amount(Object? value) => (value as num).toDouble();

Iterable<Json> _list(Object? value) => (value as List<dynamic>).cast<Json>();

Gadget gadgetFromJson(Json json) => Gadget(
  id: json['id'] as String,
  name: json['name'] as String,
  category: json['category'] as String,
  kind: GadgetKind.values.byName(json['kind'] as String),
  color: (json['color'] as num).toInt(),
  summary: json['summary'] as String,
  specs: [
    for (final spec in _list(json['specs']))
      Spec(
        label: spec['label'] as String,
        value: spec['value'] as String,
        amount: (spec['amount'] as num?)?.toDouble(),
        trait: Trait.values.asNameMap()[spec['trait']],
        isLowerBetter: spec['lowerIsBetter'] as bool,
      ),
  ],
  prices: [
    for (final point in _list(json['prices']))
      PricePoint(_at(point['since']), _amount(point['price'])),
  ],
  stock: (json['stock'] as num).toInt(),
  configurations: [
    for (final option in _list(json['configurations']))
      Configuration(
        label: option['label'] as String,
        surcharge: _amount(option['surcharge']),
      ),
  ],
  worksWith: (json['worksWith'] as List<dynamic>).cast<String>(),
  inTheBox: (json['inTheBox'] as List<dynamic>).cast<String>(),
);

Json gadgetToJson(Gadget gadget) => {
  'id': gadget.id,
  'name': gadget.name,
  'category': gadget.category,
  'kind': gadget.kind.name,
  'color': gadget.color,
  'summary': gadget.summary,
  'specs': [
    for (final spec in gadget.specs)
      {
        'label': spec.label,
        'value': spec.value,
        'amount': spec.amount,
        'trait': spec.trait?.name,
        'lowerIsBetter': spec.isLowerBetter,
      },
  ],
  'prices': [
    for (final point in gadget.prices)
      {'since': point.since.toIso8601String(), 'price': point.price},
  ],
  'stock': gadget.stock,
  'configurations': [
    for (final option in gadget.configurations)
      {'label': option.label, 'surcharge': option.surcharge},
  ],
  'worksWith': gadget.worksWith,
  'inTheBox': gadget.inTheBox,
};

PriceAlert priceAlertFromJson(Json json) => PriceAlert(
  id: json['id'] as String,
  target: _amount(json['target']),
  createdAt: _at(json['createdAt']),
);

Json priceAlertToJson(PriceAlert alert) => {
  'id': alert.id,
  'target': alert.target,
  'createdAt': alert.createdAt.toIso8601String(),
};

TradeModel tradeModelFromJson(Json json) => TradeModel(
  id: json['id'] as String,
  name: json['name'] as String,
  kind: GadgetKind.values.byName(json['kind'] as String),
  topValue: _amount(json['topValue']),
);

Json tradeModelToJson(TradeModel model) => {
  'id': model.id,
  'name': model.name,
  'kind': model.kind.name,
  'topValue': model.topValue,
};

TradeIn tradeInFromJson(Json json) => TradeIn(
  id: json['id'] as String,
  modelId: json['modelId'] as String,
  name: json['name'] as String,
  kind: GadgetKind.values.byName(json['kind'] as String),
  condition: DeviceCondition.values.byName(json['condition'] as String),
  value: _amount(json['value']),
  createdAt: _at(json['createdAt']),
  orderId: json['orderId'] as String?,
);

Json tradeInToJson(TradeIn offer) => {
  'id': offer.id,
  'modelId': offer.modelId,
  'name': offer.name,
  'kind': offer.kind.name,
  'condition': offer.condition.name,
  'value': offer.value,
  'createdAt': offer.createdAt.toIso8601String(),
  'orderId': offer.orderId,
};

CartLine cartLineFromJson(Json json) => CartLine(
  id: json['id'] as String,
  gadgetId: json['gadgetId'] as String,
  name: json['name'] as String,
  variant: json['variant'] as String,
  unitPrice: _amount(json['unitPrice']),
  quantity: (json['quantity'] as num).toInt(),
  hasShield: json['shield'] as bool,
);

Json cartLineToJson(CartLine line) => {
  'id': line.id,
  'gadgetId': line.gadgetId,
  'name': line.name,
  'variant': line.variant,
  'unitPrice': line.unitPrice,
  'quantity': line.quantity,
  'shield': line.hasShield,
};

Order orderFromJson(Json json) => Order(
  id: json['id'] as String,
  placedAt: _at(json['placedAt']),
  lines: _list(json['lines']).map(cartLineFromJson).toList(),
  discount: _amount(json['discount']),
  shipping: _amount(json['shipping']),
  credit: _amount(json['credit']),
  recipient: json['recipient'] as String,
  address: json['address'] as String,
  months: (json['months'] as num).toInt(),
  tradeInId: json['tradeInId'] as String?,
  cancelledAt: _maybeAt(json['cancelledAt']),
  returnedLineIds: (json['returned'] as List<dynamic>).cast<String>(),
  priceMatches: (json['priceMatches'] as Json).map(
    (id, amount) => MapEntry(id, _amount(amount)),
  ),
);

Json orderToJson(Order order) => {
  'id': order.id,
  'placedAt': order.placedAt.toIso8601String(),
  'lines': order.lines.map(cartLineToJson).toList(),
  'discount': order.discount,
  'shipping': order.shipping,
  'credit': order.credit,
  'recipient': order.recipient,
  'address': order.address,
  'months': order.months,
  'tradeInId': order.tradeInId,
  'cancelledAt': order.cancelledAt?.toIso8601String(),
  'returned': order.returnedLineIds,
  'priceMatches': order.priceMatches,
};

Device deviceFromJson(Json json) => Device(
  id: json['id'] as String,
  name: json['name'] as String,
  kind: GadgetKind.values.byName(json['kind'] as String),
  serial: json['serial'] as String,
  purchasedAt: _at(json['purchasedAt']),
  price: _amount(json['price']),
);

/// Only devices registered by hand are stored.
Json deviceToJson(Device device) => {
  'id': device.id,
  'name': device.name,
  'kind': device.kind.name,
  'serial': device.serial,
  'purchasedAt': device.purchasedAt.toIso8601String(),
  'price': device.price,
};

Claim claimFromJson(Json json) => Claim(
  id: json['id'] as String,
  deviceId: json['deviceId'] as String,
  deviceName: json['deviceName'] as String,
  issue: Issue.values.byName(json['issue'] as String),
  description: json['description'] as String,
  handover: Handover.values.byName(json['handover'] as String),
  cost: _amount(json['cost']),
  filedAt: _at(json['filedAt']),
  withdrawnAt: _maybeAt(json['withdrawnAt']),
);

Json claimToJson(Claim claim) => {
  'id': claim.id,
  'deviceId': claim.deviceId,
  'deviceName': claim.deviceName,
  'issue': claim.issue.name,
  'description': claim.description,
  'handover': claim.handover.name,
  'cost': claim.cost,
  'filedAt': claim.filedAt.toIso8601String(),
  'withdrawnAt': claim.withdrawnAt?.toIso8601String(),
};

Address addressFromJson(Json json) => Address(
  id: json['id'] as String,
  label: json['label'] as String,
  recipient: json['recipient'] as String,
  street: json['street'] as String,
  city: json['city'] as String,
  postcode: json['postcode'] as String,
  isDefault: json['isDefault'] as bool,
);

Json addressToJson(Address address) => {
  'id': address.id,
  'label': address.label,
  'recipient': address.recipient,
  'street': address.street,
  'city': address.city,
  'postcode': address.postcode,
  'isDefault': address.isDefault,
};

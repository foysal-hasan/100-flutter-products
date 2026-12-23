import 'package:forkful/core/core.dart';

import '../domain/food_order.dart';

RestRepository<FoodOrder> orderRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/orders',
  fromJson: _orderFromJson,
  toJson: _orderToJson,
);

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

FoodOrder _orderFromJson(Json j) => FoodOrder(
  id: j['id'] as String,
  number: j['number'] as String,
  restaurantId: j['restaurantId'] as String,
  restaurantName: j['restaurantName'] as String,
  cuisine: j['cuisine'] as String,
  color: j['color'] as int,
  items: [
    for (final i in (j['items'] as List<dynamic>).cast<Json>())
      OrderItem(
        dishId: i['dishId'] as String,
        name: i['name'] as String,
        art: i['art'] as String,
        quantity: i['quantity'] as int,
        total: i['total'] as int,
        optionIds: (i['optionIds'] as List<dynamic>).cast<String>(),
        optionNames: (i['optionNames'] as List<dynamic>).cast<String>(),
        note: i['note'] as String,
      ),
  ],
  subtotal: j['subtotal'] as int,
  delivery: j['delivery'] as int,
  service: j['service'] as int,
  discount: j['discount'] as int,
  tip: j['tip'] as int,
  address: j['address'] as String,
  instructions: j['instructions'] as String,
  payment: j['payment'] as String,
  pickup: j['pickup'] as bool,
  voucherId: j['voucherId'] as String?,
  placedAt: DateTime.parse(j['placedAt'] as String),
  minutes: j['minutes'] as int,
  scheduledFor: _date(j['scheduledFor']),
  cancelledAt: _date(j['cancelledAt']),
  issue: j['issue'] as String?,
  refunded: j['refunded'] as int,
);

Json _orderToJson(FoodOrder o) => {
  'id': o.id,
  'number': o.number,
  'restaurantId': o.restaurantId,
  'restaurantName': o.restaurantName,
  'cuisine': o.cuisine,
  'color': o.color,
  'items': [
    for (final i in o.items)
      {
        'dishId': i.dishId,
        'name': i.name,
        'art': i.art,
        'quantity': i.quantity,
        'total': i.total,
        'optionIds': i.optionIds,
        'optionNames': i.optionNames,
        'note': i.note,
      },
  ],
  'subtotal': o.subtotal,
  'delivery': o.delivery,
  'service': o.service,
  'discount': o.discount,
  'tip': o.tip,
  'address': o.address,
  'instructions': o.instructions,
  'payment': o.payment,
  'pickup': o.pickup,
  'voucherId': o.voucherId,
  'placedAt': o.placedAt.toIso8601String(),
  'minutes': o.minutes,
  'scheduledFor': o.scheduledFor?.toIso8601String(),
  'cancelledAt': o.cancelledAt?.toIso8601String(),
  'issue': o.issue,
  'refunded': o.refunded,
};

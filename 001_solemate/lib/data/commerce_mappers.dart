import 'package:solemate/core/core.dart';

import '../domain/address.dart';
import '../domain/cart_line.dart';
import '../domain/order.dart';
import '../domain/store_policy.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

CartLine cartLineFromJson(Json json) => CartLine(
  id: json['id'] as String,
  productId: json['productId'] as String,
  name: json['name'] as String,
  size: (json['size'] as num).toInt(),
  unitPrice: (json['unitPrice'] as num).toDouble(),
  quantity: (json['quantity'] as num).toInt(),
  dropId: json['dropId'] as String?,
  reservedUntil: _date(json['reservedUntil']),
);

Json cartLineToJson(CartLine line) => {
  'id': line.id,
  'productId': line.productId,
  'name': line.name,
  'size': line.size,
  'unitPrice': line.unitPrice,
  'quantity': line.quantity,
  'dropId': line.dropId,
  'reservedUntil': line.reservedUntil?.toIso8601String(),
};

ReturnRequest _returnFromJson(Json json) => ReturnRequest(
  lineIds: (json['lineIds'] as List<dynamic>).cast<String>(),
  reason: ReturnReason.values.byName(json['reason'] as String),
  requestedAt: DateTime.parse(json['requestedAt'] as String),
  refund: (json['refund'] as num).toDouble(),
);

Order orderFromJson(Json json) => Order(
  id: json['id'] as String,
  placedAt: DateTime.parse(json['placedAt'] as String),
  lines: [
    for (final line in json['lines'] as List<dynamic>)
      cartLineFromJson(line as Json),
  ],
  subtotal: (json['subtotal'] as num).toDouble(),
  discount: (json['discount'] as num).toDouble(),
  shipping: (json['shipping'] as num).toDouble(),
  recipient: json['recipient'] as String,
  address: json['address'] as String,
  method: DeliveryMethod.values.byName(json['method'] as String),
  cancelledAt: _date(json['cancelledAt']),
  returned: json['returned'] == null
      ? null
      : _returnFromJson(json['returned'] as Json),
);

Json orderToJson(Order order) => {
  'id': order.id,
  'placedAt': order.placedAt.toIso8601String(),
  'lines': order.lines.map(cartLineToJson).toList(),
  'subtotal': order.subtotal,
  'discount': order.discount,
  'shipping': order.shipping,
  'recipient': order.recipient,
  'address': order.address,
  'method': order.method.name,
  'cancelledAt': order.cancelledAt?.toIso8601String(),
  'returned': order.returned == null
      ? null
      : {
          'lineIds': order.returned!.lineIds,
          'reason': order.returned!.reason.name,
          'requestedAt': order.returned!.requestedAt.toIso8601String(),
          'refund': order.returned!.refund,
        },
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

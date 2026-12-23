import 'package:plantora/core/core.dart';

import '../domain/address.dart';
import '../domain/cart.dart';
import '../domain/order.dart';
import '../domain/plant.dart';
import '../domain/product.dart';

Plant plantFromJson(Json json) => Plant(
  id: json['id'] as String,
  name: json['name'] as String,
  latin: json['latin'] as String,
  care: CareLevel.values.byName(json['care'] as String),
  form: PlantForm.values.byName(json['form'] as String),
  price: (json['price'] as num).toDouble(),
  light: (json['light'] as num).toInt(),
  waterDays: (json['waterDays'] as num).toInt(),
  feedDays: (json['feedDays'] as num).toInt(),
  humidity: (json['humidity'] as num).toInt(),
  petSafe: json['petSafe'] as bool,
  potColor: (json['potColor'] as num).toInt(),
  description: json['description'] as String,
  tip: json['tip'] as String,
  stock: (json['stock'] as num).toInt(),
);

Json plantToJson(Plant plant) => {
  'id': plant.id,
  'name': plant.name,
  'latin': plant.latin,
  'care': plant.care.name,
  'form': plant.form.name,
  'price': plant.price,
  'light': plant.light,
  'waterDays': plant.waterDays,
  'feedDays': plant.feedDays,
  'humidity': plant.humidity,
  'petSafe': plant.petSafe,
  'potColor': plant.potColor,
  'description': plant.description,
  'tip': plant.tip,
  'stock': plant.stock,
};

Supply supplyFromJson(Json json) => Supply(
  id: json['id'] as String,
  name: json['name'] as String,
  kind: SupplyKind.values.byName(json['kind'] as String),
  size: json['size'] as String,
  price: (json['price'] as num).toDouble(),
  stock: (json['stock'] as num).toInt(),
  color: (json['color'] as num).toInt(),
  description: json['description'] as String,
  usage: json['usage'] as String,
);

Json supplyToJson(Supply supply) => {
  'id': supply.id,
  'name': supply.name,
  'kind': supply.kind.name,
  'size': supply.size,
  'price': supply.price,
  'stock': supply.stock,
  'color': supply.color,
  'description': supply.description,
  'usage': supply.usage,
};

CartLine cartLineFromJson(Json json) => CartLine(
  id: json['id'] as String,
  productId: json['productId'] as String,
  name: json['name'] as String,
  variant: json['variant'] as String,
  unitPrice: (json['unitPrice'] as num).toDouble(),
  isPlant: json['isPlant'] as bool,
  potCm: (json['potCm'] as num?)?.toInt(),
  quantity: (json['quantity'] as num).toInt(),
);

Json cartLineToJson(CartLine line) => {
  'id': line.id,
  'productId': line.productId,
  'name': line.name,
  'variant': line.variant,
  'unitPrice': line.unitPrice,
  'isPlant': line.isPlant,
  'potCm': line.potCm,
  'quantity': line.quantity,
};

Order orderFromJson(Json json) => Order(
  id: json['id'] as String,
  placedAt: DateTime.parse(json['placedAt'] as String),
  deliveryDay: DateTime.parse(json['deliveryDay'] as String),
  lines: [
    for (final line in json['lines'] as List<dynamic>)
      cartLineFromJson(line as Json),
  ],
  subtotal: (json['subtotal'] as num).toDouble(),
  discount: (json['discount'] as num).toDouble(),
  shipping: (json['shipping'] as num).toDouble(),
  recipient: json['recipient'] as String,
  address: json['address'] as String,
  cancelledAt: json['cancelledAt'] == null
      ? null
      : DateTime.parse(json['cancelledAt'] as String),
  claims: [
    for (final claim in (json['claims'] as List<dynamic>).cast<Json>())
      Claim(
        lineId: claim['lineId'] as String,
        problem: ClaimProblem.values.byName(claim['problem'] as String),
        resolution: ClaimResolution.values.byName(
          claim['resolution'] as String,
        ),
        at: DateTime.parse(claim['at'] as String),
        note: claim['note'] as String,
      ),
  ],
  plantedLineIds: (json['planted'] as List<dynamic>).cast<String>(),
);

Json orderToJson(Order order) => {
  'id': order.id,
  'placedAt': order.placedAt.toIso8601String(),
  'deliveryDay': order.deliveryDay.toIso8601String(),
  'lines': order.lines.map(cartLineToJson).toList(),
  'subtotal': order.subtotal,
  'discount': order.discount,
  'shipping': order.shipping,
  'recipient': order.recipient,
  'address': order.address,
  'cancelledAt': order.cancelledAt?.toIso8601String(),
  'claims': [
    for (final claim in order.claims)
      {
        'lineId': claim.lineId,
        'problem': claim.problem.name,
        'resolution': claim.resolution.name,
        'at': claim.at.toIso8601String(),
        'note': claim.note,
      },
  ],
  'planted': order.plantedLineIds,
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

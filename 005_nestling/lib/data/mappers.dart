import 'package:nestling/core/core.dart';

import '../domain/address.dart';
import '../domain/assembly.dart';
import '../domain/cart.dart';
import '../domain/delivery.dart';
import '../domain/furniture.dart';
import '../domain/home_access.dart';
import '../domain/order.dart';
import '../domain/samples.dart';

DateTime _at(Object? value) => DateTime.parse(value as String);

double _amount(Object? value) => (value as num).toDouble();

int _int(Object? value) => (value as num).toInt();

Iterable<Json> _list(Object? value) => (value as List<dynamic>).cast<Json>();

Furniture furnitureFromJson(Json json) => Furniture(
  id: json['id'] as String,
  name: json['name'] as String,
  room: json['room'] as String,
  kind: FurnitureKind.values.byName(json['kind'] as String),
  price: _amount(json['price']),
  material: json['material'] as String,
  finishes: (json['finishes'] as Json).cast<String, String>(),
  widthCm: _int(json['widthCm']),
  depthCm: _int(json['depthCm']),
  heightCm: _int(json['heightCm']),
  weightKg: _int(json['weightKg']),
  leadDays: _int(json['leadDays']),
  assemblyMinutes: _int(json['assemblyMinutes']),
  parcels: [
    for (final box in (json['parcels'] as List<dynamic>).cast<List<dynamic>>())
      Parcel(_int(box[0]), _int(box[1]), _int(box[2])),
  ],
  description: json['description'] as String,
  parts: [
    for (final part in _list(json['parts']))
      Part(
        code: part['code'] as String,
        name: part['name'] as String,
        count: _int(part['count']),
      ),
  ],
  steps: [
    for (final step in _list(json['steps']))
      AssemblyStep(
        title: step['title'] as String,
        detail: step['detail'] as String,
      ),
  ],
);

Json furnitureToJson(Furniture item) => {
  'id': item.id,
  'name': item.name,
  'room': item.room,
  'kind': item.kind.name,
  'price': item.price,
  'material': item.material,
  'finishes': item.finishes,
  'widthCm': item.widthCm,
  'depthCm': item.depthCm,
  'heightCm': item.heightCm,
  'weightKg': item.weightKg,
  'leadDays': item.leadDays,
  'assemblyMinutes': item.assemblyMinutes,
  'parcels': [
    for (final box in item.parcels) [box.length, box.width, box.height],
  ],
  'description': item.description,
  'parts': [
    for (final part in item.parts)
      {'code': part.code, 'name': part.name, 'count': part.count},
  ],
  'steps': [
    for (final step in item.steps) {'title': step.title, 'detail': step.detail},
  ],
};

HomeAccess homeAccessFromJson(Json json) => HomeAccess(
  id: json['id'] as String,
  doorCm: _int(json['doorCm']),
  stairsCm: _int(json['stairsCm']),
  floor: _int(json['floor']),
  hasLift: json['lift'] as bool,
);

Json homeAccessToJson(HomeAccess access) => {
  'id': access.id,
  'doorCm': access.doorCm,
  'stairsCm': access.stairsCm,
  'floor': access.floor,
  'lift': access.hasLift,
};

CartLine cartLineFromJson(Json json) => CartLine(
  id: json['id'] as String,
  furnitureId: json['furnitureId'] as String,
  name: json['name'] as String,
  finish: json['finish'] as String,
  unitPrice: _amount(json['unitPrice']),
  weightKg: _int(json['weightKg']),
  assemblyMinutes: _int(json['assemblyMinutes']),
  leadDays: _int(json['leadDays']),
  quantity: _int(json['quantity']),
);

Json cartLineToJson(CartLine line) => {
  'id': line.id,
  'furnitureId': line.furnitureId,
  'name': line.name,
  'finish': line.finish,
  'unitPrice': line.unitPrice,
  'weightKg': line.weightKg,
  'assemblyMinutes': line.assemblyMinutes,
  'leadDays': line.leadDays,
  'quantity': line.quantity,
};

DeliveryDay deliveryDayFromJson(Json json) => DeliveryDay(
  id: json['id'] as String,
  fullWindows: {
    for (final name in (json['full'] as List<dynamic>).cast<String>())
      DeliveryWindow.values.byName(name),
  },
);

Json deliveryDayToJson(DeliveryDay day) => {
  'id': day.id,
  'full': [for (final window in day.fullWindows) window.name],
};

Order orderFromJson(Json json) => Order(
  id: json['id'] as String,
  placedAt: _at(json['placedAt']),
  lines: _list(json['lines']).map(cartLineFromJson).toList(),
  discount: _amount(json['discount']),
  shipping: _amount(json['shipping']),
  service: _amount(json['service']),
  level: ServiceLevel.values.byName(json['level'] as String),
  deliveryDay: _at(json['deliveryDay']),
  window: DeliveryWindow.values.byName(json['window'] as String),
  recipient: json['recipient'] as String,
  address: json['address'] as String,
  cancelledAt: json['cancelledAt'] == null ? null : _at(json['cancelledAt']),
  returnedLineIds: (json['returned'] as List<dynamic>).cast<String>(),
);

Json orderToJson(Order order) => {
  'id': order.id,
  'placedAt': order.placedAt.toIso8601String(),
  'lines': order.lines.map(cartLineToJson).toList(),
  'discount': order.discount,
  'shipping': order.shipping,
  'service': order.service,
  'level': order.level.name,
  'deliveryDay': order.deliveryDay.toIso8601String(),
  'window': order.window.name,
  'recipient': order.recipient,
  'address': order.address,
  'cancelledAt': order.cancelledAt?.toIso8601String(),
  'returned': order.returnedLineIds,
};

SampleBox sampleBoxFromJson(Json json) => SampleBox(
  id: json['id'] as String,
  swatchIds: (json['swatches'] as List<dynamic>).cast<String>(),
  orderedAt: _at(json['orderedAt']),
  address: json['address'] as String,
);

Json sampleBoxToJson(SampleBox box) => {
  'id': box.id,
  'swatches': box.swatchIds,
  'orderedAt': box.orderedAt.toIso8601String(),
  'address': box.address,
};

AssemblyProgress assemblyProgressFromJson(Json json) => AssemblyProgress(
  id: json['id'] as String,
  doneSteps: {for (final step in json['done'] as List<dynamic>) _int(step)},
);

Json assemblyProgressToJson(AssemblyProgress progress) => {
  'id': progress.id,
  'done': progress.doneSteps.toList(),
};

PartRequest partRequestFromJson(Json json) => PartRequest(
  id: json['id'] as String,
  itemId: json['itemId'] as String,
  code: json['code'] as String,
  name: json['name'] as String,
  quantity: _int(json['quantity']),
  requestedAt: _at(json['requestedAt']),
);

Json partRequestToJson(PartRequest request) => {
  'id': request.id,
  'itemId': request.itemId,
  'code': request.code,
  'name': request.name,
  'quantity': request.quantity,
  'requestedAt': request.requestedAt.toIso8601String(),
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

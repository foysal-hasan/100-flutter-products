import 'package:velour/core/core.dart';

import '../domain/address.dart';
import '../domain/appointment.dart';
import '../domain/bag.dart';
import '../domain/garment.dart';
import '../domain/look.dart';
import '../domain/measurements.dart';
import '../domain/order.dart';
import '../domain/wardrobe.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

Garment garmentFromJson(Json json) => Garment(
  id: json['id'] as String,
  name: json['name'] as String,
  collection: json['collection'] as String,
  cut: GarmentCut.values.byName(json['cut'] as String),
  price: (json['price'] as num).toDouble(),
  colours: (json['colours'] as Json).cast<String, String>(),
  stock: (json['stock'] as Json).map((k, v) => MapEntry(k, (v as num).toInt())),
  headline: json['headline'] as String,
  description: json['description'] as String,
  fabric: json['fabric'] as String,
  care: (json['care'] as List<dynamic>).cast<String>(),
);

Json garmentToJson(Garment item) => {
  'id': item.id,
  'name': item.name,
  'collection': item.collection,
  'cut': item.cut.name,
  'price': item.price,
  'colours': item.colours,
  'stock': item.stock,
  'headline': item.headline,
  'description': item.description,
  'fabric': item.fabric,
  'care': item.care,
};

Measurements measurementsFromJson(Json json) => Measurements(
  id: json['id'] as String,
  bust: (json['bust'] as num).toInt(),
  waist: (json['waist'] as num).toInt(),
  hip: (json['hip'] as num).toInt(),
  shoe: (json['shoe'] as num).toInt(),
);

Json measurementsToJson(Measurements m) => {
  'id': m.id,
  'bust': m.bust,
  'waist': m.waist,
  'hip': m.hip,
  'shoe': m.shoe,
};

BagLine bagLineFromJson(Json json) => BagLine(
  id: json['id'] as String,
  garmentId: json['garmentId'] as String,
  name: json['name'] as String,
  colour: json['colour'] as String,
  size: json['size'] as String,
  unitPrice: (json['unitPrice'] as num).toDouble(),
  isTailored: json['tailored'] as bool,
);

Json bagLineToJson(BagLine line) => {
  'id': line.id,
  'garmentId': line.garmentId,
  'name': line.name,
  'colour': line.colour,
  'size': line.size,
  'unitPrice': line.unitPrice,
  'tailored': line.isTailored,
};

Order orderFromJson(Json json) => Order(
  id: json['id'] as String,
  kind: OrderKind.values.byName(json['kind'] as String),
  placedAt: DateTime.parse(json['placedAt'] as String),
  lines: [
    for (final line in (json['lines'] as List<dynamic>).cast<Json>())
      bagLineFromJson(line),
  ],
  discount: (json['discount'] as num).toDouble(),
  shipping: (json['shipping'] as num).toDouble(),
  recipient: json['recipient'] as String,
  address: json['address'] as String,
  cancelledAt: _date(json['cancelledAt']),
  returnedLineIds: (json['returned'] as List<dynamic>).cast<String>(),
  returnedAt: _date(json['returnedAt']),
);

Json orderToJson(Order order) => {
  'id': order.id,
  'kind': order.kind.name,
  'placedAt': order.placedAt.toIso8601String(),
  'lines': order.lines.map(bagLineToJson).toList(),
  'discount': order.discount,
  'shipping': order.shipping,
  'recipient': order.recipient,
  'address': order.address,
  'cancelledAt': order.cancelledAt?.toIso8601String(),
  'returned': order.returnedLineIds,
  'returnedAt': order.returnedAt?.toIso8601String(),
};

Look lookFromJson(Json json) => Look(
  id: json['id'] as String,
  name: json['name'] as String,
  occasion: Occasion.values.byName(json['occasion'] as String),
  note: json['note'] as String,
  pieces: {
    for (final MapEntry(:key, :value) in (json['pieces'] as Json).entries)
      LookSlot.values.byName(key): LookPiece(
        garmentId: (value as Json)['garmentId'] as String,
        colour: value['colour'] as String,
      ),
  },
);

Json lookToJson(Look look) => {
  'id': look.id,
  'name': look.name,
  'occasion': look.occasion.name,
  'note': look.note,
  'pieces': {
    for (final MapEntry(:key, :value) in look.pieces.entries)
      key.name: {'garmentId': value.garmentId, 'colour': value.colour},
  },
};

PlannedLook plannedLookFromJson(Json json) => PlannedLook(
  id: json['id'] as String,
  lookId: json['lookId'] as String,
  isWorn: json['worn'] as bool,
);

Json plannedLookToJson(PlannedLook plan) => {
  'id': plan.id,
  'lookId': plan.lookId,
  'worn': plan.isWorn,
};

Wear wearFromJson(Json json) => Wear(
  id: json['id'] as String,
  itemId: json['itemId'] as String,
  day: DateTime.parse(json['day'] as String),
);

Json wearToJson(Wear wear) => {
  'id': wear.id,
  'itemId': wear.itemId,
  'day': wear.day.toIso8601String(),
};

Stylist stylistFromJson(Json json) => Stylist(
  id: json['id'] as String,
  name: json['name'] as String,
  speciality: json['speciality'] as String,
  bio: json['bio'] as String,
  languages: json['languages'] as String,
  worksOn: (json['worksOn'] as List<dynamic>).cast<int>(),
  busyHours: {
    for (final MapEntry(:key, :value) in (json['busyHours'] as Json).entries)
      int.parse(key): (value as List<dynamic>).cast<int>(),
  },
);

Json stylistToJson(Stylist stylist) => {
  'id': stylist.id,
  'name': stylist.name,
  'speciality': stylist.speciality,
  'bio': stylist.bio,
  'languages': stylist.languages,
  'worksOn': stylist.worksOn,
  'busyHours': stylist.busyHours.map((k, v) => MapEntry('$k', v)),
};

Appointment appointmentFromJson(Json json) => Appointment(
  id: json['id'] as String,
  stylistId: json['stylistId'] as String,
  service: StylingService.values.byName(json['service'] as String),
  place: MeetingPlace.values.byName(json['place'] as String),
  startsAt: DateTime.parse(json['startsAt'] as String),
  note: json['note'] as String,
  lookId: json['lookId'] as String?,
  cancelledAt: _date(json['cancelledAt']),
);

Json appointmentToJson(Appointment a) => {
  'id': a.id,
  'stylistId': a.stylistId,
  'service': a.service.name,
  'place': a.place.name,
  'startsAt': a.startsAt.toIso8601String(),
  'note': a.note,
  'lookId': a.lookId,
  'cancelledAt': a.cancelledAt?.toIso8601String(),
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

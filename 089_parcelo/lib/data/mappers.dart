import 'package:parcelo/core/core.dart';

import '../domain/address.dart';
import '../domain/carrier.dart';
import '../domain/claim.dart';
import '../domain/shipment.dart';

DateTime _date(Json json, String key) => DateTime.parse(json[key] as String);
int _int(Json json, String key) => (json[key] as num).toInt();

Shipment shipmentFromJson(Json json) => Shipment(
  id: json['id'] as String,
  title: json['title'] as String,
  carrier: Carrier.values.byName(json['carrier'] as String),
  code: json['code'] as String,
  party: json['party'] as String,
  origin: json['origin'] as String,
  destination: json['destination'] as String,
  eta: _date(json, 'eta'),
  isOutgoing: json['isOutgoing'] as bool,
  valueCents: _int(json, 'valueCents'),
  shippingCents: _int(json, 'shippingCents'),
  dropOff: DropOff.values.byName(json['dropOff'] as String),
  dropOffNote: json['dropOffNote'] as String,
  notes: json['notes'] as String,
  isArchived: json['isArchived'] as bool,
  events: [
    for (final event in (json['events'] as List<dynamic>).cast<Json>())
      TrackingEvent(
        status: ShipmentStatus.values.byName(event['status'] as String),
        place: event['place'] as String,
        time: _date(event, 'time'),
        detail: event['detail'] as String,
      ),
  ],
);

Json shipmentToJson(Shipment shipment) => {
  'id': shipment.id,
  'title': shipment.title,
  'carrier': shipment.carrier.name,
  'code': shipment.code,
  'party': shipment.party,
  'origin': shipment.origin,
  'destination': shipment.destination,
  'eta': shipment.eta.toIso8601String(),
  'isOutgoing': shipment.isOutgoing,
  'valueCents': shipment.valueCents,
  'shippingCents': shipment.shippingCents,
  'dropOff': shipment.dropOff.name,
  'dropOffNote': shipment.dropOffNote,
  'notes': shipment.notes,
  'isArchived': shipment.isArchived,
  'events': [
    for (final event in shipment.events)
      {
        'status': event.status.name,
        'place': event.place,
        'time': event.time.toIso8601String(),
        'detail': event.detail,
      },
  ],
};

Address addressFromJson(Json json) => Address(
  id: json['id'] as String,
  name: json['name'] as String,
  street: json['street'] as String,
  town: json['town'] as String,
  postcode: json['postcode'] as String,
  phone: json['phone'] as String,
  isHome: json['isHome'] as bool,
);

Json addressToJson(Address address) => {
  'id': address.id,
  'name': address.name,
  'street': address.street,
  'town': address.town,
  'postcode': address.postcode,
  'phone': address.phone,
  'isHome': address.isHome,
};

Claim claimFromJson(Json json) => Claim(
  id: json['id'] as String,
  shipmentId: json['shipmentId'] as String,
  kind: ClaimKind.values.byName(json['kind'] as String),
  amountCents: _int(json, 'amountCents'),
  description: json['description'] as String,
  status: ClaimStatus.values.byName(json['status'] as String),
  createdAt: _date(json, 'createdAt'),
  answer: json['answer'] as String,
);

Json claimToJson(Claim claim) => {
  'id': claim.id,
  'shipmentId': claim.shipmentId,
  'kind': claim.kind.name,
  'amountCents': claim.amountCents,
  'description': claim.description,
  'status': claim.status.name,
  'createdAt': claim.createdAt.toIso8601String(),
  'answer': claim.answer,
};

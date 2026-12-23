import 'package:parcelo/core/core.dart';

import '../domain/carrier.dart';
import '../domain/shipment.dart';
import 'mappers.dart';
import 'seed_extras.dart';
import 'seed_history.dart';

const _home = 'Maple Heights';

/// Scans of a parcel handed over [started] days ago and [stages] steps along.
/// Finished parcels end [finished] days ago.
List<TrackingEvent> _scans(
  String origin,
  String destination,
  int started,
  int stages, {
  int? finished,
}) {
  final places = [origin, origin, 'Stonebridge hub', destination, destination];
  const steps = [
    ShipmentStatus.registered,
    ShipmentStatus.pickedUp,
    ShipmentStatus.inTransit,
    ShipmentStatus.outForDelivery,
    ShipmentStatus.delivered,
  ];
  final end = finished ?? 0;
  final now = DateTime.now();
  return [
    for (var i = 0; i < stages; i++)
      TrackingEvent(
        status: steps[i],
        place: places[i],
        time: i >= 3
            // Today's scans stay in the past, whatever time it is.
            ? (end == 0
                  ? now.subtract(Duration(minutes: 95 - (i - 3) * 60))
                  : seedDay(-end, i == 3 ? 8 : 13, 20))
            : seedDay(
                -(started - (started - end) * i ~/ 3),
                (started - (started - end) * i ~/ 3) == 0 ? 0 : 10 + i * 2,
                i * 17,
              ),
      ),
  ];
}

Shipment _parcel(
  int n,
  String title,
  Carrier carrier,
  String party,
  String origin, {
  required int started,
  required int stages,
  required int due,
  int value = 0,
  int? finished,
  List<TrackingEvent> extra = const [],
  DropOff dropOff = DropOff.door,
  String dropOffNote = '',
  String notes = '',
}) => Shipment(
  id: 'p$n',
  title: title,
  carrier: carrier,
  code: carrier.codeFor(48210337 + n * 91753),
  party: party,
  origin: origin,
  destination: _home,
  eta: seedDay(due, 18),
  events: [
    ..._scans(origin, _home, started, stages, finished: finished),
    ...extra,
  ],
  valueCents: value,
  dropOff: dropOff,
  dropOffNote: dropOffNote,
  notes: notes,
);

Shipment _sent(
  int n,
  String title,
  Carrier carrier,
  String party,
  String town, {
  required int started,
  required int stages,
  required int due,
  required int postage,
  int value = 0,
  int? finished,
}) => Shipment(
  id: 'o$n',
  title: title,
  carrier: carrier,
  code: carrier.codeFor(71830022 + n * 60217),
  party: party,
  origin: _home,
  destination: town,
  eta: seedDay(due, 18),
  events: _scans(_home, town, started, stages, finished: finished),
  isOutgoing: true,
  shippingCents: postage,
  valueCents: value,
);

List<Shipment> _shipments() {
  const swift = Carrier.swiftline;
  const kestrel = Carrier.kestrel;
  const road = Carrier.roadrunner;
  final now = DateTime.now();
  return [
    _parcel(
      1,
      'Walnut desk lamp',
      swift,
      'Oak & Ember',
      'Port Alder',
      started: 3,
      stages: 4,
      due: 0,
      value: 8900,
    ),
    _parcel(
      2,
      'Running shoes',
      kestrel,
      'Stride Lab',
      'Eastbrook',
      started: 2,
      stages: 3,
      due: 1,
      value: 12900,
      notes: 'Size 43. Return within 30 days if tight.',
    ),
    _parcel(
      3,
      'Ceramic mug set',
      swift,
      'Kiln & Clay',
      'Kilnford',
      started: 1,
      stages: 2,
      due: 3,
      value: 4600,
      dropOff: DropOff.safePlace,
      dropOffNote: 'Behind the green bin',
    ),
    _parcel(
      4,
      'Camera strap',
      road,
      'Fernweh Photo',
      'Westmere',
      started: 11,
      stages: 3,
      due: -8,
      value: 3900,
    ),
    _parcel(
      5,
      'Birthday gift',
      kestrel,
      'Aunt Rosalind',
      'Linwood',
      started: 1,
      stages: 1,
      due: 5,
    ),
    _parcel(
      12,
      'Espresso grinder',
      road,
      'Brewsmith',
      'Harrow Bay',
      started: 5,
      stages: 3,
      due: -1,
      value: 21900,
      dropOff: DropOff.pickupPoint,
      dropOffNote: 'Corner Books',
      extra: [
        TrackingEvent(
          status: ShipmentStatus.atPickup,
          place: _home,
          time: seedDay(-1, 15, 40),
          detail: 'Corner Books',
        ),
      ],
    ),
    _parcel(
      13,
      'Yoga mat',
      kestrel,
      'Calm Corner',
      'Greenholt',
      started: 5,
      stages: 3,
      due: -1,
      value: 5400,
      extra: [
        TrackingEvent(
          status: ShipmentStatus.attempted,
          place: _home,
          time: seedDay(-1, 11, 5),
          detail: 'Nobody was home',
        ),
      ],
    ),
    _parcel(
      14,
      'Vinyl reissue',
      Carrier.other,
      'Groove Import',
      'Coldwater',
      started: 6,
      stages: 3,
      due: 4,
      value: 3400,
      extra: [
        TrackingEvent(
          status: ShipmentStatus.customs,
          place: 'Coldwater border office',
          time: now.subtract(const Duration(hours: 20)),
          detail: 'Usually released within two days',
        ),
      ],
    ),
    for (final (n, title, carrier, party, origin, value, started, done, due)
        in deliveredParcels)
      _parcel(
        n,
        title,
        carrier,
        party,
        origin,
        started: started,
        stages: 5,
        due: due,
        finished: done,
        value: value,
      ),
    _sent(
      1,
      'Returned headphones',
      Carrier.kestrel,
      'Portside Tech',
      'Port Alder',
      started: 2,
      stages: 3,
      due: 2,
      postage: 645,
    ),
    _sent(
      2,
      'Knitted scarf',
      Carrier.roadrunner,
      'Marta Lindqvist',
      'Coldwater',
      started: 1,
      stages: 2,
      due: 3,
      postage: 810,
    ),
    _sent(
      3,
      'Signed contract',
      Carrier.swiftline,
      'Hale & Partners',
      'Eastbrook',
      started: 8,
      stages: 5,
      due: -7,
      finished: 7,
      postage: 1115,
    ),
    _sent(
      4,
      'Old textbooks',
      Carrier.kestrel,
      'Devon Achebe',
      'Linwood',
      started: 31,
      stages: 5,
      due: -26,
      finished: 26,
      postage: 1050,
    ),
  ];
}

final MockSeed mockSeed = {
  'shipments': _shipments().map(shipmentToJson).toList(),
  'addresses': seedAddresses.map(addressToJson).toList(),
  'claims': seedClaims().map(claimToJson).toList(),
};

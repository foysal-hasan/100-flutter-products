import 'package:parkspot/core/core.dart';

import '../domain/booking.dart';
import '../domain/lot.dart';
import '../domain/session.dart';
import '../domain/vehicle.dart';
import '../domain/wallet.dart';

int _int(Json json, String key) => (json[key] as num).toInt();
DateTime _date(Json json, String key) => DateTime.parse(json[key] as String);
List<int> _ints(Json json, String key) =>
    (json[key] as List<dynamic>).map((v) => (v as num).toInt()).toList();

ParkingLot lotFromJson(Json json) => ParkingLot(
  id: json['id'] as String,
  name: json['name'] as String,
  address: json['address'] as String,
  hourlyCents: _int(json, 'hourlyCents'),
  dailyCapCents: _int(json, 'dailyCapCents'),
  monthlyPassCents: _int(json, 'monthlyPassCents'),
  levels: _int(json, 'levels'),
  occupied: _ints(json, 'occupied').toSet(),
  evBays: _ints(json, 'evBays').toSet(),
  accessibleBays: _ints(json, 'accessibleBays').toSet(),
  x: (json['x'] as num).toDouble(),
  y: (json['y'] as num).toDouble(),
  opensAt: _int(json, 'opensAt'),
  closesAt: _int(json, 'closesAt'),
  amenities: [
    for (final name in json['amenities'] as List<dynamic>)
      Amenity.values.byName(name as String),
  ],
  busyByHour: _ints(json, 'busyByHour'),
  maxHeightCm: _int(json, 'maxHeightCm'),
);

Json lotToJson(ParkingLot lot) => {
  'id': lot.id,
  'name': lot.name,
  'address': lot.address,
  'hourlyCents': lot.hourlyCents,
  'dailyCapCents': lot.dailyCapCents,
  'monthlyPassCents': lot.monthlyPassCents,
  'levels': lot.levels,
  'occupied': lot.occupied.toList(),
  'evBays': lot.evBays.toList(),
  'accessibleBays': lot.accessibleBays.toList(),
  'x': lot.x,
  'y': lot.y,
  'opensAt': lot.opensAt,
  'closesAt': lot.closesAt,
  'amenities': [for (final a in lot.amenities) a.name],
  'busyByHour': lot.busyByHour,
  'maxHeightCm': lot.maxHeightCm,
};

Review reviewFromJson(Json json) => Review(
  id: json['id'] as String,
  lotId: json['lotId'] as String,
  author: json['author'] as String,
  rating: _int(json, 'rating'),
  text: json['text'] as String,
  at: _date(json, 'at'),
);

Json reviewToJson(Review review) => {
  'id': review.id,
  'lotId': review.lotId,
  'author': review.author,
  'rating': review.rating,
  'text': review.text,
  'at': review.at.toIso8601String(),
};

Vehicle vehicleFromJson(Json json) => Vehicle(
  id: json['id'] as String,
  name: json['name'] as String,
  plate: json['plate'] as String,
  kind: VehicleKind.values.byName(json['kind'] as String),
  colorValue: _int(json, 'colorValue'),
  isElectric: json['isElectric'] as bool,
  hasBadge: json['hasBadge'] as bool,
  isDefault: json['isDefault'] as bool,
);

Json vehicleToJson(Vehicle vehicle) => {
  'id': vehicle.id,
  'name': vehicle.name,
  'plate': vehicle.plate,
  'kind': vehicle.kind.name,
  'colorValue': vehicle.colorValue,
  'isElectric': vehicle.isElectric,
  'hasBadge': vehicle.hasBadge,
  'isDefault': vehicle.isDefault,
};

ParkingSession sessionFromJson(Json json) => ParkingSession(
  id: json['id'] as String,
  lotId: json['lotId'] as String,
  lotName: json['lotName'] as String,
  bay: _int(json, 'bay'),
  plate: json['plate'] as String,
  hourlyCents: _int(json, 'hourlyCents'),
  dailyCapCents: _int(json, 'dailyCapCents'),
  start: _date(json, 'start'),
  end: json['end'] == null ? null : _date(json, 'end'),
  plannedEnd: json['plannedEnd'] == null ? null : _date(json, 'plannedEnd'),
  prepaidCents: _int(json, 'prepaidCents'),
  hasPass: json['hasPass'] as bool,
  walletCents: _int(json, 'walletCents'),
  cardCents: _int(json, 'cardCents'),
  cardLabel: json['cardLabel'] as String,
  note: json['note'] as String,
);

Json sessionToJson(ParkingSession session) => {
  'id': session.id,
  'lotId': session.lotId,
  'lotName': session.lotName,
  'bay': session.bay,
  'plate': session.plate,
  'hourlyCents': session.hourlyCents,
  'dailyCapCents': session.dailyCapCents,
  'start': session.start.toIso8601String(),
  'end': session.end?.toIso8601String(),
  'plannedEnd': session.plannedEnd?.toIso8601String(),
  'prepaidCents': session.prepaidCents,
  'hasPass': session.hasPass,
  'walletCents': session.walletCents,
  'cardCents': session.cardCents,
  'cardLabel': session.cardLabel,
  'note': session.note,
};

Booking bookingFromJson(Json json) => Booking(
  id: json['id'] as String,
  lotId: json['lotId'] as String,
  lotName: json['lotName'] as String,
  bay: _int(json, 'bay'),
  plate: json['plate'] as String,
  start: _date(json, 'start'),
  end: _date(json, 'end'),
  paidCents: _int(json, 'paidCents'),
  status: BookingStatus.values.byName(json['status'] as String),
  refundedCents: _int(json, 'refundedCents'),
);

Json bookingToJson(Booking booking) => {
  'id': booking.id,
  'lotId': booking.lotId,
  'lotName': booking.lotName,
  'bay': booking.bay,
  'plate': booking.plate,
  'start': booking.start.toIso8601String(),
  'end': booking.end.toIso8601String(),
  'paidCents': booking.paidCents,
  'status': booking.status.name,
  'refundedCents': booking.refundedCents,
};

WalletEntry entryFromJson(Json json) => WalletEntry(
  id: json['id'] as String,
  kind: WalletEntryKind.values.byName(json['kind'] as String),
  amountCents: _int(json, 'amountCents'),
  at: _date(json, 'at'),
  detail: json['detail'] as String,
  referenceId: json['referenceId'] as String?,
);

Json entryToJson(WalletEntry entry) => {
  'id': entry.id,
  'kind': entry.kind.name,
  'amountCents': entry.amountCents,
  'at': entry.at.toIso8601String(),
  'detail': entry.detail,
  'referenceId': entry.referenceId,
};

PaymentCard cardFromJson(Json json) => PaymentCard(
  id: json['id'] as String,
  holder: json['holder'] as String,
  last4: json['last4'] as String,
  expiryMonth: _int(json, 'expiryMonth'),
  expiryYear: _int(json, 'expiryYear'),
  isDefault: json['isDefault'] as bool,
);

Json cardToJson(PaymentCard card) => {
  'id': card.id,
  'holder': card.holder,
  'last4': card.last4,
  'expiryMonth': card.expiryMonth,
  'expiryYear': card.expiryYear,
  'isDefault': card.isDefault,
};

ParkingPass passFromJson(Json json) => ParkingPass(
  id: json['id'] as String,
  lotId: json['lotId'] as String,
  lotName: json['lotName'] as String,
  plate: json['plate'] as String,
  from: _date(json, 'from'),
  until: _date(json, 'until'),
  priceCents: _int(json, 'priceCents'),
);

Json passToJson(ParkingPass pass) => {
  'id': pass.id,
  'lotId': pass.lotId,
  'lotName': pass.lotName,
  'plate': pass.plate,
  'from': pass.from.toIso8601String(),
  'until': pass.until.toIso8601String(),
  'priceCents': pass.priceCents,
};

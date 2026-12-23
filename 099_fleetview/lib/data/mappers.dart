import 'package:fleetview/core/core.dart';

import '../domain/audit.dart';
import '../domain/driver.dart';
import '../domain/fuel.dart';
import '../domain/trip.dart';
import '../domain/vehicle.dart';
import '../domain/workshop.dart';

DateTime _date(Object? value) => DateTime.parse(value! as String);

DateTime? _maybeDate(Object? value) => value == null ? null : _date(value);

Vehicle vehicleFromJson(Json json) => Vehicle(
  id: json['id'] as String,
  name: json['name'] as String,
  plate: json['plate'] as String,
  kind: VehicleKind.values.byName(json['kind'] as String),
  driverId: json['driverId'] as String,
  placeId: json['placeId'] as String,
  inWorkshop: json['inWorkshop'] as bool,
  odometer: json['odometer'] as int,
  servicedKm: json['servicedKm'] as int,
  servicedAt: _date(json['servicedAt']),
  serviceKm: json['serviceKm'] as int,
  serviceMonths: json['serviceMonths'] as int,
  fuel: (json['fuel'] as num).toDouble(),
  tank: json['tank'] as int,
  payloadKg: json['payloadKg'] as int,
  papers: {
    for (final MapEntry(:key, :value) in (json['papers'] as Json).entries)
      Paper.values.byName(key): _date(value),
  },
);

Json vehicleToJson(Vehicle v) => {
  'id': v.id,
  'name': v.name,
  'plate': v.plate,
  'kind': v.kind.name,
  'driverId': v.driverId,
  'placeId': v.placeId,
  'inWorkshop': v.inWorkshop,
  'odometer': v.odometer,
  'servicedKm': v.servicedKm,
  'servicedAt': v.servicedAt.toIso8601String(),
  'serviceKm': v.serviceKm,
  'serviceMonths': v.serviceMonths,
  'fuel': v.fuel,
  'tank': v.tank,
  'payloadKg': v.payloadKg,
  'papers': {
    for (final MapEntry(:key, :value) in v.papers.entries)
      key.name: value.toIso8601String(),
  },
};

Driver driverFromJson(Json json) => Driver(
  id: json['id'] as String,
  name: json['name'] as String,
  phone: json['phone'] as String,
  licences: {...(json['licences'] as List<dynamic>).cast<String>()},
  licenceUntil: _date(json['licenceUntil']),
  onLeave: json['onLeave'] as bool,
);

Json driverToJson(Driver d) => {
  'id': d.id,
  'name': d.name,
  'phone': d.phone,
  'licences': d.licences.toList(),
  'licenceUntil': d.licenceUntil.toIso8601String(),
  'onLeave': d.onLeave,
};

SafetyEvent safetyFromJson(Json json) => SafetyEvent(
  id: json['id'] as String,
  driverId: json['driverId'] as String,
  vehicleId: json['vehicleId'] as String,
  kind: SafetyKind.values.byName(json['kind'] as String),
  at: _date(json['at']),
  coached: json['coached'] as bool,
);

Json safetyToJson(SafetyEvent e) => {
  'id': e.id,
  'driverId': e.driverId,
  'vehicleId': e.vehicleId,
  'kind': e.kind.name,
  'at': e.at.toIso8601String(),
  'coached': e.coached,
};

Trip tripFromJson(Json json) => Trip(
  id: json['id'] as String,
  vehicleId: json['vehicleId'] as String,
  driverId: json['driverId'] as String,
  fromId: json['fromId'] as String,
  toId: json['toId'] as String,
  departAt: _date(json['departAt']),
  cargo: json['cargo'] as String,
  weightKg: json['weightKg'] as int,
  status: TripStatus.values.byName(json['status'] as String),
  startedAt: _maybeDate(json['startedAt']),
  deliveredAt: _maybeDate(json['deliveredAt']),
  receivedBy: json['receivedBy'] as String,
);

Json tripToJson(Trip t) => {
  'id': t.id,
  'vehicleId': t.vehicleId,
  'driverId': t.driverId,
  'fromId': t.fromId,
  'toId': t.toId,
  'departAt': t.departAt.toIso8601String(),
  'cargo': t.cargo,
  'weightKg': t.weightKg,
  'status': t.status.name,
  'startedAt': t.startedAt?.toIso8601String(),
  'deliveredAt': t.deliveredAt?.toIso8601String(),
  'receivedBy': t.receivedBy,
};

WorkOrder orderFromJson(Json json) => WorkOrder(
  id: json['id'] as String,
  vehicleId: json['vehicleId'] as String,
  title: json['title'] as String,
  createdAt: _date(json['createdAt']),
  isService: json['isService'] as bool,
  grounds: json['grounds'] as bool,
  status: OrderStatus.values.byName(json['status'] as String),
  note: json['note'] as String,
  approvedBy: json['approvedBy'] as String,
  dueOn: _maybeDate(json['dueOn']),
  doneAt: _maybeDate(json['doneAt']),
  lines: [
    for (final l in (json['lines'] as List<dynamic>).cast<Json>())
      CostLine(
        l['label'] as String,
        l['cents'] as int,
        isLabour: l['isLabour'] as bool,
      ),
  ],
);

Json orderToJson(WorkOrder o) => {
  'id': o.id,
  'vehicleId': o.vehicleId,
  'title': o.title,
  'createdAt': o.createdAt.toIso8601String(),
  'isService': o.isService,
  'grounds': o.grounds,
  'status': o.status.name,
  'note': o.note,
  'approvedBy': o.approvedBy,
  'dueOn': o.dueOn?.toIso8601String(),
  'doneAt': o.doneAt?.toIso8601String(),
  'lines': [
    for (final l in o.lines)
      {'label': l.label, 'cents': l.cents, 'isLabour': l.isLabour},
  ],
};

Inspection inspectionFromJson(Json json) => Inspection(
  id: json['id'] as String,
  vehicleId: json['vehicleId'] as String,
  at: _date(json['at']),
  by: json['by'] as String,
  note: json['note'] as String,
  failed: {
    for (final name in json['failed'] as List<dynamic>)
      CheckItem.values.byName(name as String),
  },
);

Json inspectionToJson(Inspection i) => {
  'id': i.id,
  'vehicleId': i.vehicleId,
  'at': i.at.toIso8601String(),
  'by': i.by,
  'note': i.note,
  'failed': [for (final f in i.failed) f.name],
};

FuelLog fuelFromJson(Json json) => FuelLog(
  id: json['id'] as String,
  vehicleId: json['vehicleId'] as String,
  date: _date(json['date']),
  litres: (json['litres'] as num).toDouble(),
  cents: json['cents'] as int,
  odometer: json['odometer'] as int,
  isFull: json['isFull'] as bool,
);

Json fuelToJson(FuelLog l) => {
  'id': l.id,
  'vehicleId': l.vehicleId,
  'date': l.date.toIso8601String(),
  'litres': l.litres,
  'cents': l.cents,
  'odometer': l.odometer,
  'isFull': l.isFull,
};

AuditEntry auditFromJson(Json json) => AuditEntry(
  id: json['id'] as String,
  at: _date(json['at']),
  actor: json['actor'] as String,
  text: json['text'] as String,
  vehicleId: json['vehicleId'] as String,
);

Json auditToJson(AuditEntry e) => {
  'id': e.id,
  'at': e.at.toIso8601String(),
  'actor': e.actor,
  'text': e.text,
  'vehicleId': e.vehicleId,
};

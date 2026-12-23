import 'package:medimate/core/core.dart';

import '../domain/care.dart';
import '../domain/dose.dart';
import '../domain/medication.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

double _double(Object? value) => (value! as num).toDouble();

List<int> _ints(Object? value) => [
  for (final n in value as List<dynamic>? ?? const []) (n as num).toInt(),
];

Medication medicationFromJson(Json json) => Medication(
  id: json['id'] as String,
  personId: json['personId'] as String? ?? Person.selfId,
  name: json['name'] as String,
  strength: json['strength'] as String,
  form: MedForm.values.asNameMap()[json['form']] ?? MedForm.tablet,
  color: (json['color'] as num).toInt(),
  repeat: Repeat.values.asNameMap()[json['repeat']] ?? Repeat.daily,
  weekdays: _ints(json['weekdays']),
  intervalDays: (json['intervalDays'] as num?)?.toInt() ?? 2,
  times: _ints(json['times']),
  quantity: _double(json['quantity']),
  stock: _double(json['stock']),
  startDate: DateTime.parse(json['startDate'] as String),
  endDate: _date(json['endDate']),
  pausedFrom: _date(json['pausedFrom']),
  meal: MealTiming.values.asNameMap()[json['meal']] ?? MealTiming.any,
  contactId: json['contactId'] as String?,
  notes: json['notes'] as String? ?? '',
  minHoursBetween: (json['minHoursBetween'] as num?)?.toInt(),
  maxPerDay: (json['maxPerDay'] as num?)?.toInt(),
);

Json medicationToJson(Medication m) => {
  'id': m.id,
  'personId': m.personId,
  'name': m.name,
  'strength': m.strength,
  'form': m.form.name,
  'color': m.color,
  'repeat': m.repeat.name,
  'weekdays': m.weekdays,
  'intervalDays': m.intervalDays,
  'times': m.times,
  'quantity': m.quantity,
  'stock': m.stock,
  'startDate': m.startDate.toIso8601String(),
  'endDate': m.endDate?.toIso8601String(),
  'pausedFrom': m.pausedFrom?.toIso8601String(),
  'meal': m.meal.name,
  'contactId': m.contactId,
  'notes': m.notes,
  'minHoursBetween': m.minHoursBetween,
  'maxPerDay': m.maxPerDay,
};

DoseLog doseFromJson(Json json) => DoseLog(
  id: json['id'] as String,
  medicationId: json['medicationId'] as String,
  day: DateTime.parse(json['day'] as String),
  minutes: (json['minutes'] as num).toInt(),
  status: DoseStatus.values.byName(json['status'] as String),
  at: DateTime.parse(json['at'] as String),
  quantity: _double(json['quantity']),
  note: json['note'] as String? ?? '',
);

Json doseToJson(DoseLog d) => {
  'id': d.id,
  'medicationId': d.medicationId,
  'day': d.day.toIso8601String(),
  'minutes': d.minutes,
  'status': d.status.name,
  'at': d.at.toIso8601String(),
  'quantity': d.quantity,
  'note': d.note,
};

Refill refillFromJson(Json json) => Refill(
  id: json['id'] as String,
  medicationId: json['medicationId'] as String,
  at: DateTime.parse(json['at'] as String),
  quantity: _double(json['quantity']),
  cost: (json['cost'] as num?)?.toDouble(),
);

Json refillToJson(Refill r) => {
  'id': r.id,
  'medicationId': r.medicationId,
  'at': r.at.toIso8601String(),
  'quantity': r.quantity,
  'cost': r.cost,
};

Person personFromJson(Json json) => Person(
  id: json['id'] as String,
  name: json['name'] as String,
  relation: json['relation'] as String,
  color: (json['color'] as num).toInt(),
);

Json personToJson(Person p) => {
  'id': p.id,
  'name': p.name,
  'relation': p.relation,
  'color': p.color,
};

CareContact contactFromJson(Json json) => CareContact(
  id: json['id'] as String,
  kind: ContactKind.values.asNameMap()[json['kind']] ?? ContactKind.doctor,
  name: json['name'] as String,
  specialty: json['specialty'] as String? ?? '',
  phone: json['phone'] as String? ?? '',
  address: json['address'] as String? ?? '',
);

Json contactToJson(CareContact c) => {
  'id': c.id,
  'kind': c.kind.name,
  'name': c.name,
  'specialty': c.specialty,
  'phone': c.phone,
  'address': c.address,
};

Visit visitFromJson(Json json) => Visit(
  id: json['id'] as String,
  personId: json['personId'] as String,
  contactId: json['contactId'] as String,
  at: DateTime.parse(json['at'] as String),
  purpose: json['purpose'] as String,
  notes: json['notes'] as String? ?? '',
);

Json visitToJson(Visit v) => {
  'id': v.id,
  'personId': v.personId,
  'contactId': v.contactId,
  'at': v.at.toIso8601String(),
  'purpose': v.purpose,
  'notes': v.notes,
};

Measurement measurementFromJson(Json json) => Measurement(
  id: json['id'] as String,
  personId: json['personId'] as String,
  kind: MeasureKind.values.byName(json['kind'] as String),
  value: _double(json['value']),
  secondValue: (json['secondValue'] as num?)?.toDouble(),
  at: DateTime.parse(json['at'] as String),
  note: json['note'] as String? ?? '',
);

Json measurementToJson(Measurement m) => {
  'id': m.id,
  'personId': m.personId,
  'kind': m.kind.name,
  'value': m.value,
  'secondValue': m.secondValue,
  'at': m.at.toIso8601String(),
  'note': m.note,
};

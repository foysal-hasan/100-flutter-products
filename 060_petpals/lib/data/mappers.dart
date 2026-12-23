import 'package:petpals/core/core.dart';

import '../domain/application.dart';
import '../domain/care.dart';
import '../domain/home_match.dart';
import '../domain/pet.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

int _int(Object? value) => (value as num? ?? 0).toInt();
double _double(Object? value) => (value as num? ?? 0).toDouble();

Shelter shelterFromJson(Json j) => Shelter(
  id: j['id'] as String,
  name: j['name'] as String,
  about: j['about'] as String,
  address: j['address'] as String,
  phone: j['phone'] as String,
  distanceKm: _double(j['distanceKm']),
  hours: j['hours'] as String,
);

Json shelterToJson(Shelter s) => {
  'id': s.id,
  'name': s.name,
  'about': s.about,
  'address': s.address,
  'phone': s.phone,
  'distanceKm': s.distanceKm,
  'hours': s.hours,
};

Pet petFromJson(Json j) => Pet(
  id: j['id'] as String,
  name: j['name'] as String,
  species: Species.values.byName(j['species'] as String),
  breed: j['breed'] as String,
  born: DateTime.parse(j['born'] as String),
  size: PetSize.values.byName(j['size'] as String),
  about: j['about'] as String,
  color: Color(_int(j['color'])),
  shelterId: j['shelterId'] as String?,
  energy: Energy.values.byName(j['energy'] as String? ?? 'playful'),
  goodWithKids: j['kids'] as bool? ?? false,
  goodWithDogs: j['dogs'] as bool? ?? true,
  goodWithCats: j['cats'] as bool? ?? true,
  needsGarden: j['garden'] as bool? ?? false,
  maxHoursAlone: (j['maxHoursAlone'] as num? ?? 8).toInt(),
  specialNeeds: j['specialNeeds'] as String? ?? '',
  fee: _int(j['fee']),
  favourite: j['favourite'] as bool? ?? false,
  owned: j['owned'] as bool? ?? false,
  since: _date(j['since']),
  chip: j['chip'] as String? ?? '',
  allergies: j['allergies'] as String? ?? '',
  vet: j['vet'] as String? ?? '',
  targetWeight: (j['targetWeight'] as num?)?.toDouble(),
);

Json petToJson(Pet p) => {
  'id': p.id,
  'name': p.name,
  'species': p.species.name,
  'breed': p.breed,
  'born': p.born.toIso8601String(),
  'size': p.size.name,
  'about': p.about,
  'color': p.color.toARGB32(),
  'shelterId': p.shelterId,
  'energy': p.energy.name,
  'kids': p.goodWithKids,
  'dogs': p.goodWithDogs,
  'cats': p.goodWithCats,
  'garden': p.needsGarden,
  'maxHoursAlone': p.maxHoursAlone,
  'specialNeeds': p.specialNeeds,
  'fee': p.fee,
  'favourite': p.favourite,
  'owned': p.owned,
  'since': p.since?.toIso8601String(),
  'chip': p.chip,
  'allergies': p.allergies,
  'vet': p.vet,
  'targetWeight': p.targetWeight,
};

HomeProfile homeFromJson(Json j) => HomeProfile(
  type: HomeType.values.byName(j['type'] as String),
  hasGarden: j['garden'] as bool,
  hasKids: j['kids'] as bool,
  hasDogs: j['dogs'] as bool,
  hasCats: j['cats'] as bool,
  hoursAlone: _int(j['hoursAlone']),
  activity: Energy.values.byName(j['activity'] as String),
  isExperienced: j['experienced'] as bool,
  phone: j['phone'] as String? ?? '',
  isComplete: j['complete'] as bool? ?? false,
);

Json homeToJson(HomeProfile h) => {
  'id': h.id,
  'type': h.type.name,
  'garden': h.hasGarden,
  'kids': h.hasKids,
  'dogs': h.hasDogs,
  'cats': h.hasCats,
  'hoursAlone': h.hoursAlone,
  'activity': h.activity.name,
  'experienced': h.isExperienced,
  'phone': h.phone,
  'complete': h.isComplete,
};

AdoptionApplication applicationFromJson(Json j) => AdoptionApplication(
  id: j['id'] as String,
  petId: j['petId'] as String,
  applicant: j['applicant'] as String,
  phone: j['phone'] as String,
  home: j['home'] as String,
  reason: j['reason'] as String,
  sentAt: DateTime.parse(j['sentAt'] as String),
  visitAt: _date(j['visitAt']),
  closedAt: _date(j['closedAt']),
  isAdopted: j['adopted'] as bool? ?? false,
);

Json applicationToJson(AdoptionApplication a) => {
  'id': a.id,
  'petId': a.petId,
  'applicant': a.applicant,
  'phone': a.phone,
  'home': a.home,
  'reason': a.reason,
  'sentAt': a.sentAt.toIso8601String(),
  'visitAt': a.visitAt?.toIso8601String(),
  'closedAt': a.closedAt?.toIso8601String(),
  'adopted': a.isAdopted,
};

CareTask taskFromJson(Json j) => CareTask(
  id: j['id'] as String,
  petId: j['petId'] as String,
  type: CareType.values.byName(j['type'] as String),
  title: j['title'] as String,
  due: DateTime.parse(j['due'] as String),
  everyDays: _int(j['everyDays']),
);

Json taskToJson(CareTask t) => {
  'id': t.id,
  'petId': t.petId,
  'type': t.type.name,
  'title': t.title,
  'due': t.due.toIso8601String(),
  'everyDays': t.everyDays,
};

CareRecord recordFromJson(Json j) => CareRecord(
  id: j['id'] as String,
  petId: j['petId'] as String,
  type: CareType.values.byName(j['type'] as String),
  title: j['title'] as String,
  date: DateTime.parse(j['date'] as String),
  cost: _double(j['cost']),
  validUntil: _date(j['validUntil']),
  note: j['note'] as String? ?? '',
);

Json recordToJson(CareRecord r) => {
  'id': r.id,
  'petId': r.petId,
  'type': r.type.name,
  'title': r.title,
  'date': r.date.toIso8601String(),
  'cost': r.cost,
  'validUntil': r.validUntil?.toIso8601String(),
  'note': r.note,
};

WeighIn weightFromJson(Json j) => WeighIn(
  id: j['id'] as String,
  petId: j['petId'] as String,
  kilos: _double(j['kilos']),
  date: DateTime.parse(j['date'] as String),
);

Json weightToJson(WeighIn w) => {
  'id': w.id,
  'petId': w.petId,
  'kilos': w.kilos,
  'date': w.date.toIso8601String(),
};

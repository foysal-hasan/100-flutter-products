import 'package:petpals/core/core.dart';

import '../domain/people.dart';
import '../domain/pet.dart';

Member memberFromJson(Json j) => Member(
  id: j['id'] as String,
  name: j['name'] as String,
  handle: j['handle'] as String,
  bio: j['bio'] as String,
  joinedAt: DateTime.parse(j['joinedAt'] as String),
);

Json memberToJson(Member m) => {
  'id': m.id,
  'name': m.name,
  'handle': m.handle,
  'bio': m.bio,
  'joinedAt': m.joinedAt.toIso8601String(),
};

Bond bondFromJson(Json j) => Bond(
  memberId: j['memberId'] as String,
  kind: BondKind.values.byName(j['kind'] as String),
  since: DateTime.parse(j['since'] as String),
);

Json bondToJson(Bond b) => {
  'id': b.id,
  'memberId': b.memberId,
  'kind': b.kind.name,
  'since': b.since.toIso8601String(),
};

Report reportFromJson(Json j) => Report(
  id: j['id'] as String,
  target: ReportTarget.values.byName(j['target'] as String),
  targetId: j['targetId'] as String,
  reason: ReportReason.values.byName(j['reason'] as String),
  note: j['note'] as String? ?? '',
  createdAt: DateTime.parse(j['createdAt'] as String),
);

Json reportToJson(Report r) => {
  'id': r.id,
  'target': r.target.name,
  'targetId': r.targetId,
  'reason': r.reason.name,
  'note': r.note,
  'createdAt': r.createdAt.toIso8601String(),
};

PetAlert alertFromJson(Json j) => PetAlert(
  id: j['id'] as String,
  authorId: j['authorId'] as String,
  isLost: j['lost'] as bool,
  petId: j['petId'] as String?,
  species: Species.values.byName(j['species'] as String),
  color: Color((j['color'] as num).toInt()),
  title: j['title'] as String,
  details: j['details'] as String,
  place: j['place'] as String,
  distanceKm: (j['distanceKm'] as num).toDouble(),
  at: DateTime.parse(j['at'] as String),
  resolvedAt: j['resolvedAt'] == null
      ? null
      : DateTime.parse(j['resolvedAt'] as String),
);

Json alertToJson(PetAlert a) => {
  'id': a.id,
  'authorId': a.authorId,
  'lost': a.isLost,
  'petId': a.petId,
  'species': a.species.name,
  'color': a.color.toARGB32(),
  'title': a.title,
  'details': a.details,
  'place': a.place,
  'distanceKm': a.distanceKm,
  'at': a.at.toIso8601String(),
  'resolvedAt': a.resolvedAt?.toIso8601String(),
};

Sighting sightingFromJson(Json j) => Sighting(
  id: j['id'] as String,
  alertId: j['alertId'] as String,
  authorId: j['authorId'] as String,
  text: j['text'] as String,
  place: j['place'] as String? ?? '',
  at: DateTime.parse(j['at'] as String),
);

Json sightingToJson(Sighting s) => {
  'id': s.id,
  'alertId': s.alertId,
  'authorId': s.authorId,
  'text': s.text,
  'place': s.place,
  'at': s.at.toIso8601String(),
};

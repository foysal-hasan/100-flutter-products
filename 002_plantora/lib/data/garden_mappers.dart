import 'package:plantora/core/core.dart';

import '../domain/garden.dart';
import '../domain/space.dart';

Space spaceFromJson(Json json) => Space(
  id: json['id'] as String,
  name: json['name'] as String,
  light: (json['light'] as num).toInt(),
  humidity: (json['humidity'] as num).toInt(),
);

Json spaceToJson(Space space) => {
  'id': space.id,
  'name': space.name,
  'light': space.light,
  'humidity': space.humidity,
};

GardenPlant gardenPlantFromJson(Json json) => GardenPlant(
  id: json['id'] as String,
  speciesId: json['speciesId'] as String,
  nickname: json['nickname'] as String,
  spaceId: json['spaceId'] as String?,
  potCm: (json['potCm'] as num).toInt(),
  acquiredAt: DateTime.parse(json['acquiredAt'] as String),
  snoozedUntil: {
    for (final MapEntry(:key, :value) in (json['snoozed'] as Json).entries)
      CareKind.values.byName(key): DateTime.parse(value as String),
  },
);

Json gardenPlantToJson(GardenPlant plant) => {
  'id': plant.id,
  'speciesId': plant.speciesId,
  'nickname': plant.nickname,
  'spaceId': plant.spaceId,
  'potCm': plant.potCm,
  'acquiredAt': plant.acquiredAt.toIso8601String(),
  'snoozed': {
    for (final MapEntry(:key, :value) in plant.snoozedUntil.entries)
      key.name: value.toIso8601String(),
  },
};

CareEvent careEventFromJson(Json json) => CareEvent(
  id: json['id'] as String,
  plantId: json['plantId'] as String,
  kind: CareKind.values.byName(json['kind'] as String),
  at: DateTime.parse(json['at'] as String),
);

Json careEventToJson(CareEvent event) => {
  'id': event.id,
  'plantId': event.plantId,
  'kind': event.kind.name,
  'at': event.at.toIso8601String(),
};

JournalEntry journalEntryFromJson(Json json) => JournalEntry(
  id: json['id'] as String,
  plantId: json['plantId'] as String,
  at: DateTime.parse(json['at'] as String),
  heightCm: (json['heightCm'] as num).toDouble(),
  health: (json['health'] as num).toInt(),
  note: json['note'] as String,
);

Json journalEntryToJson(JournalEntry entry) => {
  'id': entry.id,
  'plantId': entry.plantId,
  'at': entry.at.toIso8601String(),
  'heightCm': entry.heightCm,
  'health': entry.health,
  'note': entry.note,
};

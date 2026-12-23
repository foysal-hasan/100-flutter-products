import 'package:stridemap/core/core.dart';

import '../domain/gear.dart';
import '../domain/race.dart';
import '../domain/run.dart';
import '../domain/workout.dart';

List<int> _ints(Object? value) => [
  for (final n in value as List<dynamic>? ?? const []) (n as num).toInt(),
];

RunType _type(Object? value) =>
    RunType.values.asNameMap()[value] ?? RunType.easy;

Run runFromJson(Json json) => Run(
  id: json['id'] as String,
  title: json['title'] as String,
  type: _type(json['type']),
  startedAt: DateTime.parse(json['startedAt'] as String),
  distanceKm: (json['distanceKm'] as num).toDouble(),
  seconds: (json['seconds'] as num).toInt(),
  splits: _ints(json['splits']),
  elevation: _ints(json['elevation']),
  routeSeed: (json['routeSeed'] as num).toInt(),
  routeId: json['routeId'] as String?,
  shoeId: json['shoeId'] as String?,
  effort: (json['effort'] as num?)?.toInt() ?? 3,
  heartRate: (json['heartRate'] as num?)?.toInt(),
  notes: json['notes'] as String? ?? '',
  isManual: json['isManual'] as bool? ?? false,
);

Json runToJson(Run run) => {
  'id': run.id,
  'title': run.title,
  'type': run.type.name,
  'startedAt': run.startedAt.toIso8601String(),
  'distanceKm': run.distanceKm,
  'seconds': run.seconds,
  'splits': run.splits,
  'elevation': run.elevation,
  'routeSeed': run.routeSeed,
  'routeId': run.routeId,
  'shoeId': run.shoeId,
  'effort': run.effort,
  'heartRate': run.heartRate,
  'notes': run.notes,
  'isManual': run.isManual,
};

Shoe shoeFromJson(Json json) => Shoe(
  id: json['id'] as String,
  name: json['name'] as String,
  brand: json['brand'] as String,
  color: (json['color'] as num).toInt(),
  startKm: (json['startKm'] as num).toDouble(),
  limitKm: (json['limitKm'] as num).toDouble(),
  retired: json['retired'] as bool? ?? false,
);

Json shoeToJson(Shoe shoe) => {
  'id': shoe.id,
  'name': shoe.name,
  'brand': shoe.brand,
  'color': shoe.color,
  'startKm': shoe.startKm,
  'limitKm': shoe.limitKm,
  'retired': shoe.retired,
};

SavedRoute routeFromJson(Json json) => SavedRoute(
  id: json['id'] as String,
  name: json['name'] as String,
  area: json['area'] as String,
  distanceKm: (json['distanceKm'] as num).toDouble(),
  elevationGain: (json['elevationGain'] as num).toInt(),
  surface: json['surface'] as String,
  seed: (json['seed'] as num).toInt(),
  favorite: json['favorite'] as bool? ?? false,
);

Json routeToJson(SavedRoute route) => {
  'id': route.id,
  'name': route.name,
  'area': route.area,
  'distanceKm': route.distanceKm,
  'elevationGain': route.elevationGain,
  'surface': route.surface,
  'seed': route.seed,
  'favorite': route.favorite,
};

Workout workoutFromJson(Json json) => Workout(
  id: json['id'] as String,
  date: DateTime.parse(json['date'] as String),
  type: _type(json['type']),
  distanceKm: (json['distanceKm'] as num).toDouble(),
  targetPace: (json['targetPace'] as num?)?.toInt(),
  note: json['note'] as String? ?? '',
  skipped: json['skipped'] as bool? ?? false,
);

Json workoutToJson(Workout workout) => {
  'id': workout.id,
  'date': workout.date.toIso8601String(),
  'type': workout.type.name,
  'distanceKm': workout.distanceKm,
  'targetPace': workout.targetPace,
  'note': workout.note,
  'skipped': workout.skipped,
};

Race raceFromJson(Json json) => Race(
  id: json['id'] as String,
  name: json['name'] as String,
  location: json['location'] as String,
  date: DateTime.parse(json['date'] as String),
  distanceKm: (json['distanceKm'] as num).toDouble(),
  targetSeconds: (json['targetSeconds'] as num).toInt(),
  resultRunId: json['resultRunId'] as String?,
);

Json raceToJson(Race race) => {
  'id': race.id,
  'name': race.name,
  'location': race.location,
  'date': race.date.toIso8601String(),
  'distanceKm': race.distanceKm,
  'targetSeconds': race.targetSeconds,
  'resultRunId': race.resultRunId,
};

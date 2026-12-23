import 'package:pulsefit/core/core.dart';

import '../domain/body.dart';
import '../domain/movement.dart';
import '../domain/plan.dart';
import '../domain/workout.dart';

RestRepository<Program> programRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/programs',
  fromJson: programFromJson,
  toJson: programToJson,
);

RestRepository<WorkoutLog> workoutRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/workouts',
  fromJson: _workoutFromJson,
  toJson: _workoutToJson,
);

RestRepository<Movement> movementRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/exercises',
  fromJson: (json) => Movement(
    id: json['id'] as String,
    name: json['name'] as String,
    muscle: json['muscle'] as String,
    equipment: json['equipment'] as String,
    cues: (json['cues'] as List<dynamic>? ?? const []).cast<String>(),
    custom: json['custom'] as bool? ?? false,
  ),
  toJson: (m) => {
    'id': m.id,
    'name': m.name,
    'muscle': m.muscle,
    'equipment': m.equipment,
    'cues': m.cues,
    'custom': m.custom,
  },
);

RestRepository<PlanDay> planRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/plan',
  fromJson: (json) => PlanDay(
    weekday: json['weekday'] as int,
    programId: json['programId'] as String,
    since: DateTime.parse(json['since'] as String),
    skipped: [
      for (final day in json['skipped'] as List<dynamic>? ?? const [])
        DateTime.parse(day as String),
    ],
  ),
  toJson: (p) => {
    'id': p.id,
    'weekday': p.weekday,
    'programId': p.programId,
    'since': p.since.toIso8601String(),
    'skipped': [for (final day in p.skipped) day.toIso8601String()],
  },
);

RestRepository<BodyEntry> bodyRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/body',
  fromJson: (json) => BodyEntry(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    weight: (json['weight'] as num).toDouble(),
    bodyFat: (json['bodyFat'] as num?)?.toDouble(),
    waist: (json['waist'] as num?)?.toDouble(),
  ),
  toJson: (b) => {
    'id': b.id,
    'date': b.date.toIso8601String(),
    'weight': b.weight,
    'bodyFat': b.bodyFat,
    'waist': b.waist,
  },
);

Program programFromJson(Json json) => Program(
  id: json['id'] as String,
  title: json['title'] as String,
  level: json['level'] as String,
  focus: json['focus'] as String,
  color: json['color'] as int,
  summary: json['summary'] as String? ?? '',
  custom: json['custom'] as bool? ?? false,
  exercises: [
    for (final e in (json['exercises'] as List<dynamic>).cast<Json>())
      Exercise(
        name: e['name'] as String,
        muscle: e['muscle'] as String,
        sets: e['sets'] as int,
        reps: e['reps'] as int,
        weight: (e['weight'] as num).toDouble(),
        restSeconds: e['rest'] as int,
      ),
  ],
);

Json programToJson(Program p) => {
  'id': p.id,
  'title': p.title,
  'level': p.level,
  'focus': p.focus,
  'color': p.color,
  'summary': p.summary,
  'custom': p.custom,
  'exercises': [
    for (final e in p.exercises)
      {
        'name': e.name,
        'muscle': e.muscle,
        'sets': e.sets,
        'reps': e.reps,
        'weight': e.weight,
        'rest': e.restSeconds,
      },
  ],
};

List<SetLog> setsFromJson(Object? json) => [
  for (final s in (json! as List<dynamic>).cast<Json>())
    SetLog(
      exercise: s['exercise'] as String,
      weight: (s['weight'] as num).toDouble(),
      reps: s['reps'] as int,
      warmUp: s['warmUp'] as bool? ?? false,
    ),
];

List<Json> setsToJson(List<SetLog> sets) => [
  for (final s in sets)
    {
      'exercise': s.exercise,
      'weight': s.weight,
      'reps': s.reps,
      'warmUp': s.warmUp,
    },
];

WorkoutLog _workoutFromJson(Json json) => WorkoutLog(
  id: json['id'] as String,
  title: json['title'] as String,
  date: DateTime.parse(json['date'] as String),
  seconds: json['seconds'] as int,
  sets: setsFromJson(json['sets']),
  programId: json['programId'] as String?,
  notes: json['notes'] as String? ?? '',
  effort: json['effort'] as int? ?? 0,
);

Json _workoutToJson(WorkoutLog w) => {
  'id': w.id,
  'title': w.title,
  'date': w.date.toIso8601String(),
  'seconds': w.seconds,
  'sets': setsToJson(w.sets),
  'programId': w.programId,
  'notes': w.notes,
  'effort': w.effort,
};

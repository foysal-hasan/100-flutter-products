import 'package:sleepwell/core/core.dart';

import '../domain/night.dart';
import '../domain/schedule.dart';

RestRepository<Night> nightRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/nights',
  fromJson: (json) => Night(
    id: json['id'] as String,
    bedtime: DateTime.parse(json['bedtime'] as String),
    wakeTime: DateTime.parse(json['wakeTime'] as String),
    quality: json['quality'] as int,
    latency: json['latency'] as int? ?? 0,
    awakenings: json['awakenings'] as int? ?? 0,
    awakeMinutes: json['awakeMinutes'] as int? ?? 0,
    factors: [
      for (final f in json['factors'] as List<dynamic>? ?? const [])
        Factor.values.byName(f as String),
    ],
    note: json['note'] as String? ?? '',
  ),
  toJson: (n) => {
    'id': n.id,
    'bedtime': n.bedtime.toIso8601String(),
    'wakeTime': n.wakeTime.toIso8601String(),
    'quality': n.quality,
    'latency': n.latency,
    'awakenings': n.awakenings,
    'awakeMinutes': n.awakeMinutes,
    'factors': [for (final f in n.factors) f.name],
    'note': n.note,
  },
);

RestRepository<Nap> napRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/naps',
  fromJson: (json) => Nap(
    id: json['id'] as String,
    start: DateTime.parse(json['start'] as String),
    minutes: json['minutes'] as int,
  ),
  toJson: (n) => {
    'id': n.id,
    'start': n.start.toIso8601String(),
    'minutes': n.minutes,
  },
);

RestRepository<Dream> dreamRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/dreams',
  fromJson: (json) => Dream(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    title: json['title'] as String,
    text: json['text'] as String,
    vividness: json['vividness'] as int? ?? 3,
    lucid: json['lucid'] as bool? ?? false,
  ),
  toJson: (d) => {
    'id': d.id,
    'date': d.date.toIso8601String(),
    'title': d.title,
    'text': d.text,
    'vividness': d.vividness,
    'lucid': d.lucid,
  },
);

RestRepository<RoutineStep> routineRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/routine',
  fromJson: (json) => RoutineStep(
    id: json['id'] as String,
    title: json['title'] as String,
    minutes: json['minutes'] as int,
    position: json['position'] as int,
  ),
  toJson: (s) => {
    'id': s.id,
    'title': s.title,
    'minutes': s.minutes,
    'position': s.position,
  },
);

RestRepository<RoutineLog> routineLogRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/routinelogs',
      fromJson: (json) => RoutineLog(
        id: json['id'] as String,
        done: (json['done'] as List<dynamic>).cast<String>(),
      ),
      toJson: (l) => {'id': l.id, 'done': l.done},
    );

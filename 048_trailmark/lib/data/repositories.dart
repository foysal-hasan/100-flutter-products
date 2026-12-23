import 'package:trailmark/core/core.dart';

import '../domain/community.dart';
import '../domain/hike.dart';
import '../domain/plan.dart';
import '../domain/trail.dart';

double _double(Object? v) => (v as num).toDouble();
DateTime _date(Object? v) => DateTime.parse(v as String);

RestRepository<Trail> trailRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/trails',
  fromJson: (json) => Trail(
    id: json['id'] as String,
    name: json['name'] as String,
    region: json['region'] as String,
    about: json['about'] as String,
    km: _double(json['km']),
    difficulty: Difficulty.values.byName(json['difficulty'] as String),
    elevation: [for (final v in json['elevation'] as List<dynamic>) _double(v)],
    shape: TrailShape.values.byName(json['shape'] as String),
    features: [
      for (final f in json['features'] as List<dynamic>)
        TrailFeature.values.byName(f as String),
    ],
    waypoints: [
      for (final w in (json['waypoints'] as List<dynamic>).cast<Json>())
        Waypoint(
          km: _double(w['km']),
          name: w['name'] as String,
          kind: WaypointKind.values.byName(w['kind'] as String),
        ),
    ],
    firstMonth: json['firstMonth'] as int,
    lastMonth: json['lastMonth'] as int,
    trailhead: json['trailhead'] as String,
  ),
  toJson: (t) => {
    'id': t.id,
    'name': t.name,
    'region': t.region,
    'about': t.about,
    'km': t.km,
    'difficulty': t.difficulty.name,
    'elevation': t.elevation,
    'shape': t.shape.name,
    'features': [for (final f in t.features) f.name],
    'waypoints': [
      for (final w in t.waypoints)
        {'km': w.km, 'name': w.name, 'kind': w.kind.name},
    ],
    'firstMonth': t.firstMonth,
    'lastMonth': t.lastMonth,
    'trailhead': t.trailhead,
  },
);

RestRepository<TrailList> listRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/lists',
  fromJson: (json) => TrailList(
    id: json['id'] as String,
    name: json['name'] as String,
    trailIds: (json['trailIds'] as List<dynamic>).cast<String>(),
  ),
  toJson: (l) => {'id': l.id, 'name': l.name, 'trailIds': l.trailIds},
);

RestRepository<PlannedHike> planRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/plans',
  fromJson: (json) => PlannedHike(
    id: json['id'] as String,
    trailId: json['trailId'] as String,
    start: _date(json['start']),
    people: json['people'] as int,
    note: json['note'] as String,
    packed: (json['packed'] as List<dynamic>).cast<String>(),
  ),
  toJson: (p) => {
    'id': p.id,
    'trailId': p.trailId,
    'start': p.start.toIso8601String(),
    'people': p.people,
    'note': p.note,
    'packed': p.packed,
  },
);

RestRepository<Hike> hikeRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/hikes',
  fromJson: (json) => Hike(
    id: json['id'] as String,
    trailId: json['trailId'] as String,
    trailName: json['trailName'] as String,
    km: _double(json['km']),
    gain: _double(json['gain']),
    summit: _double(json['summit']),
    minutes: json['minutes'] as int,
    date: _date(json['date']),
    effort: json['effort'] as int,
    note: json['note'] as String,
    finished: json['finished'] as bool,
  ),
  toJson: (h) => {
    'id': h.id,
    'trailId': h.trailId,
    'trailName': h.trailName,
    'km': h.km,
    'gain': h.gain,
    'summit': h.summit,
    'minutes': h.minutes,
    'date': h.date.toIso8601String(),
    'effort': h.effort,
    'note': h.note,
    'finished': h.finished,
  },
);

RestRepository<Challenge> challengeRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/challenges',
  fromJson: (json) => Challenge(
    id: json['id'] as String,
    title: json['title'] as String,
    kind: ChallengeKind.values.byName(json['kind'] as String),
    target: _double(json['target']),
    start: _date(json['start']),
    end: _date(json['end']),
    joined: json['joined'] as bool,
  ),
  toJson: (c) => {
    'id': c.id,
    'title': c.title,
    'kind': c.kind.name,
    'target': c.target,
    'start': c.start.toIso8601String(),
    'end': c.end.toIso8601String(),
    'joined': c.joined,
  },
);

RestRepository<Review> reviewRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/reviews',
  fromJson: (json) => Review(
    id: json['id'] as String,
    trailId: json['trailId'] as String,
    author: json['author'] as String,
    stars: json['stars'] as int,
    text: json['text'] as String,
    date: _date(json['date']),
    mine: json['mine'] as bool? ?? false,
  ),
  toJson: (r) => {
    'id': r.id,
    'trailId': r.trailId,
    'author': r.author,
    'stars': r.stars,
    'text': r.text,
    'date': r.date.toIso8601String(),
    'mine': r.mine,
  },
);

RestRepository<ConditionReport> conditionRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/conditions',
      fromJson: (json) => ConditionReport(
        id: json['id'] as String,
        trailId: json['trailId'] as String,
        status: TrailStatus.values.byName(json['status'] as String),
        note: json['note'] as String,
        author: json['author'] as String,
        date: _date(json['date']),
        mine: json['mine'] as bool? ?? false,
      ),
      toJson: (r) => {
        'id': r.id,
        'trailId': r.trailId,
        'status': r.status.name,
        'note': r.note,
        'author': r.author,
        'date': r.date.toIso8601String(),
        'mine': r.mine,
      },
    );

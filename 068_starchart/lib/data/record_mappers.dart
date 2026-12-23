import 'package:starchart/core/core.dart';

import '../domain/deep_sky.dart';
import '../domain/events.dart';
import '../domain/observation.dart';
import '../domain/site.dart';

RestRepository<Site> siteRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/sites',
  fromJson: (json) => Site(
    id: json['id'] as String,
    name: json['name'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    utcOffsetMinutes: json['utcOffsetMinutes'] as int,
    darkness: json['darkness'] as int,
  ),
  toJson: (s) => {
    'id': s.id,
    'name': s.name,
    'latitude': s.latitude,
    'longitude': s.longitude,
    'utcOffsetMinutes': s.utcOffsetMinutes,
    'darkness': s.darkness,
  },
);

RestRepository<Observation> observationRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/observations',
      fromJson: (json) => Observation(
        id: json['id'] as String,
        targetId: json['targetId'] as String,
        at: DateTime.parse(json['at'] as String),
        siteName: json['siteName'] as String,
        instrument: Instrument.values.byName(json['instrument'] as String),
        rating: json['rating'] as int,
        notes: json['notes'] as String? ?? '',
      ),
      toJson: (o) => {
        'id': o.id,
        'targetId': o.targetId,
        'at': o.at.toIso8601String(),
        'siteName': o.siteName,
        'instrument': o.instrument.name,
        'rating': o.rating,
        'notes': o.notes,
      },
    );

RestRepository<PlanItem> planRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/plan',
  fromJson: (json) => PlanItem(
    id: json['id'] as String,
    addedAt: DateTime.parse(json['addedAt'] as String),
  ),
  toJson: (p) => {'id': p.id, 'addedAt': p.addedAt.toIso8601String()},
);

RestRepository<MeteorShower> showerRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/showers',
  fromJson: (json) => MeteorShower(
    id: json['id'] as String,
    name: json['name'] as String,
    peakMonth: json['peakMonth'] as int,
    peakDay: json['peakDay'] as int,
    rate: json['rate'] as int,
    parent: json['parent'] as String,
    ra: (json['ra'] as num).toDouble(),
    dec: (json['dec'] as num).toDouble(),
    note: json['note'] as String,
  ),
  toJson: (s) => {
    'id': s.id,
    'name': s.name,
    'peakMonth': s.peakMonth,
    'peakDay': s.peakDay,
    'rate': s.rate,
    'parent': s.parent,
    'ra': s.ra,
    'dec': s.dec,
    'note': s.note,
  },
);

RestRepository<Eclipse> eclipseRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/eclipses',
  fromJson: (json) => Eclipse(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    isSolar: json['isSolar'] as bool,
    type: json['type'] as String,
    region: json['region'] as String,
  ),
  toJson: (e) => {
    'id': e.id,
    'date': e.date.toIso8601String(),
    'isSolar': e.isSolar,
    'type': e.type,
    'region': e.region,
  },
);

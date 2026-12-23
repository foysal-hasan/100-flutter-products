import 'package:starchart/core/core.dart';

import '../domain/constellation.dart';
import '../domain/deep_sky.dart';
import '../domain/planet.dart';

double _number(Object? json) => (json! as num).toDouble();

RestRepository<Planet> planetRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/planets',
  fromJson: (json) => Planet(
    id: json['id'] as String,
    name: json['name'] as String,
    tagline: json['tagline'] as String,
    color: json['color'] as int,
    bandColor: json['bandColor'] as int,
    hasRings: json['hasRings'] as bool,
    isBanded: json['isBanded'] as bool,
    gravity: _number(json['gravity']),
    distanceAu: _number(json['distanceAu']),
    diameterKm: json['diameterKm'] as int,
    dayHours: _number(json['dayHours']),
    yearDays: _number(json['yearDays']),
    moons: json['moons'] as int,
    temperature: json['temperature'] as int,
    tilt: _number(json['tilt']),
    escapeVelocity: _number(json['escapeVelocity']),
    facts: (json['facts'] as List<dynamic>).cast<String>(),
    howToSee: json['howToSee'] as String,
  ),
  toJson: (p) => {
    'id': p.id,
    'name': p.name,
    'tagline': p.tagline,
    'color': p.color,
    'bandColor': p.bandColor,
    'hasRings': p.hasRings,
    'isBanded': p.isBanded,
    'gravity': p.gravity,
    'distanceAu': p.distanceAu,
    'diameterKm': p.diameterKm,
    'dayHours': p.dayHours,
    'yearDays': p.yearDays,
    'moons': p.moons,
    'temperature': p.temperature,
    'tilt': p.tilt,
    'escapeVelocity': p.escapeVelocity,
    'facts': p.facts,
    'howToSee': p.howToSee,
  },
);

RestRepository<Constellation> constellationRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/constellations',
      fromJson: (json) => Constellation(
        id: json['id'] as String,
        name: json['name'] as String,
        meaning: json['meaning'] as String,
        season: json['season'] as String,
        story: json['story'] as String,
        tip: json['tip'] as String,
        stars: [
          for (final s in (json['stars'] as List<dynamic>).cast<Json>())
            Star(
              name: s['name'] as String,
              constellation:
                  s['constellation'] as String? ?? json['name'] as String,
              ra: _number(s['ra']),
              dec: _number(s['dec']),
              magnitude: _number(s['magnitude']),
              color: StarColor.values.byName(s['color'] as String),
              lightYears: (s['lightYears'] as num?)?.toDouble(),
            ),
        ],
        lines: [
          for (final l
              in (json['lines'] as List<dynamic>).cast<List<dynamic>>())
            (l[0] as int, l[1] as int),
        ],
      ),
      toJson: (c) => {
        'id': c.id,
        'name': c.name,
        'meaning': c.meaning,
        'season': c.season,
        'story': c.story,
        'tip': c.tip,
        'stars': [
          for (final s in c.stars)
            {
              'name': s.name,
              'constellation': s.constellation,
              'ra': s.ra,
              'dec': s.dec,
              'magnitude': s.magnitude,
              'color': s.color.name,
              'lightYears': s.lightYears,
            },
        ],
        'lines': [
          for (final (a, b) in c.lines) [a, b],
        ],
      },
    );

RestRepository<DeepSkyObject> deepSkyRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/deep-sky',
      fromJson: (json) => DeepSkyObject(
        id: json['id'] as String,
        name: json['name'] as String,
        catalogue: json['catalogue'] as String,
        type: DeepSkyType.values.byName(json['type'] as String),
        constellation: json['constellation'] as String,
        ra: _number(json['ra']),
        dec: _number(json['dec']),
        magnitude: _number(json['magnitude']),
        distance: json['distance'] as String,
        instrument: Instrument.values.byName(json['instrument'] as String),
        description: json['description'] as String,
      ),
      toJson: (d) => {
        'id': d.id,
        'name': d.name,
        'catalogue': d.catalogue,
        'type': d.type.name,
        'constellation': d.constellation,
        'ra': d.ra,
        'dec': d.dec,
        'magnitude': d.magnitude,
        'distance': d.distance,
        'instrument': d.instrument.name,
        'description': d.description,
      },
    );

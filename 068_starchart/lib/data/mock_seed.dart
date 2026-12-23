import 'package:starchart/core/core.dart';

import 'seed_deep_sky.dart';
import 'seed_deep_south.dart';
import 'seed_events.dart';
import 'seed_log.dart';
import 'seed_north.dart';
import 'seed_planets.dart';
import 'seed_south.dart';

final MockSeed mockSeed = {
  'planets': seedPlanets,
  'constellations': [...seedSouth, ...seedNorth, ...seedDeepSouth],
  'deep-sky': seedDeepSky,
  'showers': seedShowers,
  'eclipses': seedEclipses,
  'sites': seedSites,
  'observations': seedObservations,
  'plan': seedPlan(),
};

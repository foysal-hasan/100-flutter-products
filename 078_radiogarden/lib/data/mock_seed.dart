import 'package:radiogarden/core/core.dart';

import 'seed_listener.dart';
import 'seed_programs.dart';
import 'seed_stations.dart';
import 'seed_tracks.dart';

/// Initial contents of the mock backend. Dates are relative to first launch.
final MockSeed mockSeed = {
  'stations': seedStations,
  'cities': seedCities,
  'programs': seedPrograms,
  'tracks': seedTracks,
  'follows': seedFollows,
  'songs': seedSongs,
  'recordings': seedRecordings,
  'sessions': seedSessions,
  'alarms': seedAlarms,
};

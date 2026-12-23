import 'package:railmate/core/core.dart';

import 'mappers.dart';
import 'seed_network.dart';
import 'seed_traveller.dart';

final MockSeed mockSeed = {
  'stations': seedStations,
  'lines': seedLines,
  'trains': [for (final t in seedTrains) trainToJson(t)],
  'tickets': seedTickets,
  'passes': seedPasses,
  'routes': seedRoutes,
};

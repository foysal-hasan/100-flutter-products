import 'package:hirely/core/core.dart';

import 'seed_candidate.dart';
import 'seed_companies.dart';
import 'seed_jobs.dart';

/// Timestamp [days] ago, negative for the future.
String seedAgo(num days) => DateTime.now()
    .subtract(Duration(minutes: (days * 24 * 60).round() + 90))
    .toIso8601String();

final MockSeed mockSeed = {
  'jobs': seedJobs,
  'companies': seedCompanies,
  'reviews': seedReviews,
  'follows': [
    {'id': 'o1'},
    {'id': 'o9'},
  ],
  'saved_jobs': [
    for (final (id, days) in [('j12', 1), ('j6', 2), ('j16', 4), ('j17', 5)])
      {'id': id, 'at': seedAgo(days)},
  ],
  'saved_searches': [
    {
      'id': 's1',
      'name': 'Flutter roles',
      'query': 'flutter',
      'remoteOnly': false,
      'minSalary': 70,
      'lastSeen': seedAgo(1.5),
      'alerts': true,
    },
    {
      'id': 's2',
      'name': 'Remote engineering',
      'query': '',
      'field': 'engineering',
      'remoteOnly': true,
      'minSalary': 0,
      'lastSeen': seedAgo(0.02),
      'alerts': true,
    },
  ],
  'profile': seedProfile,
  'applications': seedApplications,
  'interviews': seedInterviews,
  'documents': seedDocuments,
  'conversations': seedConversations,
};

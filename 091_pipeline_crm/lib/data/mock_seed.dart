import 'package:pipeline_crm/core/core.dart';

import 'seed_deals.dart';
import 'seed_history.dart';
import 'seed_people.dart';
import 'seed_quotes.dart';

/// Timestamp [offset] days from today.
String seedDay(int offset, [int hour = 10]) {
  final now = DateTime.now();
  return DateTime(
    now.year,
    now.month,
    now.day + offset,
    hour,
  ).toIso8601String();
}

final MockSeed mockSeed = {
  'companies': seedCompanies,
  'contacts': seedContacts,
  'members': seedMembers,
  'catalog': seedCatalog,
  'quotes': seedQuotes,
  'deals': seedDeals,
  'activities': seedActivities,
  'notes': seedNotes,
  'audit': seedAudit,
};

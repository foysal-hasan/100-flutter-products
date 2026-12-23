import 'package:petpals/core/core.dart';

import 'seed_care.dart';
import 'seed_nearby.dart';
import 'seed_pets.dart';

/// Id the mock backend gives the demo account.
const demoUser = 'demo';

/// [hour] o'clock, [days] from today; negative days are in the past.
String dayAt(int days, [int hour = 9]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days, hour).toIso8601String();
}

String hoursAgo(num hours) => DateTime.now()
    .subtract(Duration(minutes: (hours * 60).round()))
    .toIso8601String();

Json _bond(String member, String kind, int days) => {
  'id': '${kind}_$member',
  'memberId': member,
  'kind': kind,
  'since': dayAt(-days),
};

final MockSeed mockSeed = {
  'pets': seedPets,
  'shelters': [
    {
      'id': 's1',
      'name': 'Harrow Lane Shelter',
      'about':
          'A volunteer-run shelter for dogs and cats. Every animal lives with a foster family for at least a week before adoption, so we know them well.',
      'address': '12 Harrow Lane',
      'phone': '555 0110',
      'distanceKm': 3.2,
      'hours': 'Tuesday to Sunday, 10:00 to 17:30',
    },
    {
      'id': 's2',
      'name': 'Second Chance Paws',
      'about':
          'Specialised in older animals and those with medical needs. We share vet costs for the first six months.',
      'address': '4 Mill Yard',
      'phone': '555 0136',
      'distanceKm': 7.5,
      'hours': 'Tuesday to Sunday, 10:00 to 17:30',
    },
    {
      'id': 's3',
      'name': 'The Burrow',
      'about':
          'Rabbits only. We match pairs, teach you to read ears, and lend out a starter pen.',
      'address': 'Orchard Road 88',
      'phone': '555 0171',
      'distanceKm': 11.0,
      'hours': 'Tuesday to Sunday, 10:00 to 17:30',
    },
  ],
  'home': [
    {
      'id': 'me',
      'type': 'house',
      'garden': true,
      'kids': true,
      'dogs': true,
      'cats': true,
      'hoursAlone': 5,
      'activity': 'playful',
      'experienced': true,
      'phone': '555 0142',
      'complete': true,
    },
  ],
  'applications': [
    {
      'id': 'ap1',
      'petId': 'a6',
      'applicant': DemoAccount.name,
      'phone': '555 0142',
      'home': 'House with garden',
      'reason':
          'We have a garden, two calm pets and someone at home most of the day. Juno would join our morning runs.',
      'sentAt': hoursAgo(31),
    },
    {
      'id': 'ap2',
      'petId': 'a10',
      'applicant': DemoAccount.name,
      'phone': '555 0142',
      'home': 'House with garden',
      'reason': 'Luna could use a friend who is as chatty as she is.',
      'sentAt': dayAt(-9),
      'visitAt': dayAt(-1, 14),
    },
    {
      'id': 'ap3',
      'petId': 'a5',
      'applicant': DemoAccount.name,
      'phone': '555 0142',
      'home': 'House with garden',
      'reason': 'We fell for the photo.',
      'sentAt': dayAt(-40),
      'closedAt': dayAt(-38),
    },
  ],
  'tasks': seedTasks,
  'records': seedRecords,
  'weights': seedWeights,
  'alerts': seedAlerts,
  'sightings': seedSightings,
  'members': seedMembers,
  'bonds': [_bond('dex', 'block', 40), _bond('ivy', 'mute', 12)],
  'reports': <Json>[],
};

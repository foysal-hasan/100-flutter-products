import 'package:petpals/core/core.dart';

import 'mock_seed.dart';

Json _member(String id, String name, String handle, String bio, int days) => {
  'id': id,
  'name': name,
  'handle': handle,
  'bio': bio,
  'joinedAt': dayAt(-days),
};

final List<Json> seedMembers = [
  _member(
    'nina',
    'Nina Farrell',
    'ninaf',
    'Walks four dogs, owns one of them.',
    520,
  ),
  _member('owen', 'Owen Blake', 'owenb', 'Cat person in denial.', 410),
  _member('mei', 'Mei Sato', 'meis', 'Vet nurse at Maple Street.', 690),
  _member(
    'karl',
    'Karl Jensen',
    'karlj',
    'Jogs along the canal every morning.',
    240,
  ),
  _member(
    'ada',
    'Ada Obi',
    'adao',
    'Two rabbits, one very tolerant sofa.',
    130,
  ),
  _member(
    'vince',
    'Vince Carrow',
    'vincec',
    'Buying and selling all breeds.',
    9,
  ),
  _member('dex', 'Dex Calder', 'dexc', 'Miracle flea powder, half price.', 90),
  _member('ivy', 'Ivy Marsh', 'ivym', 'Forty photos of one hamster.', 160),
];

Json _alert(
  String id,
  String author,
  String species,
  int color,
  num hours,
  double km,
  String title,
  String place,
  String details, {
  bool lost = true,
  num? resolved,
}) => {
  'id': id,
  'authorId': author,
  'lost': lost,
  'species': species,
  'color': color,
  'at': hoursAgo(hours),
  'distanceKm': km,
  'title': title,
  'place': place,
  'details': details,
  'resolvedAt': resolved == null ? null : hoursAgo(resolved),
};

final List<Json> seedAlerts = [
  _alert(
    'l1',
    'nina',
    'dog',
    0xFF9A6B3F,
    6,
    0.8,
    'Rusty, brown terrier',
    'Canal bridge, east side',
    'Slipped his lead when a bus braked. Red collar, tag with my number. Shy with strangers: please do not chase him, just call.',
  ),
  _alert(
    'l2',
    'owen',
    'cat',
    0xFF3F3F46,
    40,
    1.4,
    'Shadow, black cat',
    'Elm Court car park',
    'White spot under the chin. Usually comes home for dinner and did not. Might be stuck in a garage or cellar.',
  ),
  _alert(
    'l3',
    'karl',
    'cat',
    0xFFD9A066,
    20,
    2.1,
    'Ginger cat, no collar',
    'Bakery on Dock Road',
    'Friendly, well fed, clearly somebody\'s. Staying in my spare room until we find the family.',
    lost: false,
  ),
  _alert(
    'l4',
    'ada',
    'rabbit',
    0xFFA8A29E,
    90,
    3.6,
    'Grey rabbit in the park',
    'North Park playground',
    'Tame and very hungry. The Burrow is keeping it for now.',
    lost: false,
  ),
  _alert(
    'l5',
    'mei',
    'dog',
    0xFFE7C9A0,
    160,
    2.7,
    'Poppy, cream poodle',
    'Station forecourt',
    'Found by a commuter two stops away. Thank you all!',
    resolved: 130,
  ),
  _alert(
    'l6',
    'vince',
    'dog',
    0xFF78716C,
    12,
    4.4,
    'Puppies for sale, cheap',
    'Message me',
    'All breeds, no papers needed, cash only.',
  ),
];

Json _sighting(
  String id,
  String alert,
  String author,
  num hours,
  String text, [
  String place = '',
]) => {
  'id': id,
  'alertId': alert,
  'authorId': author,
  'at': hoursAgo(hours),
  'text': text,
  'place': place,
};

final List<Json> seedSightings = [
  _sighting(
    'i1',
    'l1',
    'karl',
    4,
    'Saw him trotting north along the towpath. He looked fine but would not come closer.',
    'Towpath near lock 3',
  ),
  _sighting(
    'i2',
    'l1',
    'mei',
    2.5,
    'Left water and one of my jumpers by the lock. Dogs often come back to the same spot.',
    'Lock 3',
  ),
  _sighting('i3', 'l1', 'vince', 2, 'I can sell you a new one.'),
  _sighting(
    'i4',
    'l2',
    'nina',
    22,
    'Heard meowing behind the blue garage door this morning. The caretaker has the key.',
    'Elm Court, garage 7',
  ),
  _sighting(
    'i5',
    'l3',
    'ada',
    12,
    'Looks like the cat from number 14. I will ring the bell tonight.',
  ),
];

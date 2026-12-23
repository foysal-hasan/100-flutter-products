import 'package:podwave/core/core.dart';

/// Title, minutes, notes and chapters separated by `/`. Newest first.
const Map<String, List<(String, int, String, String)>> _episodes = {
  's1': [
    (
      'The lighthouse that moved',
      38,
      'A keeper\'s granddaughter explains how a village shifted 400 tonnes of stone eleven metres inland, and why nobody told the ships.',
      'A door in Harbour Lane/Eleven metres/The night of the move/What the ships saw',
    ),
    (
      'A map with one wrong road',
      31,
      'Cartographer Lise Amund admits to the street she invented, and meets the family who bought a house on it.',
      'The invented street/A trap for copycats/Moving in/Correcting the map',
    ),
    (
      'Letters to nobody',
      44,
      'For nineteen years a postman kept the letters that had no address. This spring he began to answer them.',
      'The drawer/First reply/A child\'s question/The one he will not open',
    ),
    (
      'The clock mender of Pell Row',
      27,
      'Four hundred clocks, each telling a different time, and one customer who prefers it that way.',
      'Ticking/Four hundred opinions/Noon, eventually',
    ),
    (
      'Someone else\'s umbrella',
      35,
      'We follow one lost umbrella through six owners and one very good concert.',
      'Lost property/The violinist/Rain at last/Back on the hook',
    ),
  ],
  's2': [
    (
      'Why naps work',
      29,
      'Twenty minutes in the dark can do what an hour cannot. Leo tries every length and regrets one of them.',
      'The afternoon dip/Twenty minutes/The ninety-minute trap/Listener question',
    ),
    (
      'The octopus problem',
      41,
      'An aquarium keeps losing crabs. The suspect has eight arms, three hearts and an alibi.',
      'The missing crabs/Three hearts/Caught on camera/What it means to plan',
    ),
    (
      'Counting every ant',
      33,
      'How do you count something that will not stand still? A statistician and an entomologist disagree politely.',
      'A square metre/Sampling/Twenty quadrillion/Why it matters',
    ),
    (
      'Salt, ice and stubborn roads',
      26,
      'Beetroot juice melts ice. So why do we keep reaching for salt?',
      'Freezing point/Beetroot/A bridge in winter',
    ),
  ],
  's3': [
    (
      'Pricing your first product',
      36,
      'A candle maker doubles her price on air and we call her back a month later.',
      'The spreadsheet/Doubling it/One month on/Your homework',
    ),
    (
      'Firing a customer kindly',
      24,
      'The email that ended a bad contract, read line by line with the person who wrote it.',
      'Warning signs/The email/The reply',
    ),
    (
      'The boring advantage',
      32,
      'A plumbing firm with a waiting list explains why it answers the phone.',
      'Answering the phone/Vans and vouchers/When to say no',
    ),
    (
      'Two founders, one salary',
      39,
      'What happens to a friendship when the money runs out in March.',
      'January/March/The kitchen table/What we wrote down',
    ),
  ],
  's4': [
    (
      'The missing violin',
      47,
      'Season three opens on the last ferry of the year. A case is found on deck. It is empty, and still warm.',
      'Last ferry/The empty case/Passenger list/A name crossed out',
    ),
    (
      'Room 12, part one',
      42,
      'Every guest at the Meridian remembers the storm. Nobody remembers who had the room at the end of the hall.',
      'Check-in/The storm/Fourteen guests/The key',
    ),
    (
      'Room 12, part two',
      45,
      'The housekeeper changes her story, and inspector Maud Kestrel changes her mind.',
      'A second statement/The laundry/Low tide/Room 12',
    ),
    (
      'What the ferryman carried',
      40,
      'A bonus episode for followers: the first case Maud Kestrel never closed.',
      'Fog/The parcel/Two shores',
    ),
  ],
  's5': [
    (
      'Bread, salt and patience',
      34,
      'Oksana bakes the loaf her grandmother measured in handfuls. We weigh the handfuls.',
      'Handfuls/The first rise/Mistakes/Recipe by ear',
    ),
    (
      'The last tomato',
      22,
      'It is October, there is one tomato left, and three people want it.',
      'October/Three claims/Recipe by ear',
    ),
    (
      'Dinner for one',
      28,
      'Cooking for yourself is not a consolation prize. A widower and a student swap menus.',
      'Tuesday night/A proper plate/Leftovers/Recipe by ear',
    ),
    (
      'Soup for a crowd',
      37,
      'Ninety litres, one spoon, and the volunteer who has never tasted it.',
      'Five in the morning/Ninety litres/Doors open/Recipe by ear',
    ),
  ],
  's6': [
    (
      'Penalty kicks and pressure',
      30,
      'A goalkeeper, a pianist and a surgeon compare the walk to the spot.',
      'Twelve yards/The pianist/The surgeon/Breathing out',
    ),
    (
      'The slowest runner',
      25,
      'Ada finished last in forty races. In the forty-first she had company.',
      'Back marker/Race forty-one/Clearing the cones',
    ),
    (
      'Coaching your rival',
      33,
      'Two fencers share a coach, a car and, on Sunday, a final.',
      'The drive/Two plans/Sunday',
    ),
  ],
  's7': [
    (
      'Code nobody reads',
      43,
      'Ten thousand lines, one maintainer and a comment that says "sorry". Yuki and Sam decide what to delete.',
      'Kettle on/The apology/What to delete/Tests first/Second cup',
    ),
    (
      'Passwords after passwords',
      38,
      'Passkeys, explained with a coat check and two biscuits.',
      'Kettle on/The coat check/Losing your phone/Second cup',
    ),
    (
      'The friendly outage',
      35,
      'A payment system fails on a Friday. Everyone stays calm, and that is the story.',
      'Kettle on/16.02 on Friday/The timeline/No blame/Second cup',
    ),
    (
      'Names, dates and other lies',
      40,
      'Your form rejects a real person\'s name. Let us fix that before lunch.',
      'Kettle on/One letter long/Time zones/Second cup',
    ),
  ],
  's8': [
    (
      'Rain on a tin roof',
      60,
      'An hour of steady summer rain, recorded in a boathouse. No voices after the first minute.',
      '',
    ),
    (
      'A walk through pines',
      45,
      'Elin describes a slow path to a lake. Most listeners never reach it.',
      'The gate/Under the pines/The lake',
    ),
    (
      'Night train',
      52,
      'A sleeper carriage between two towns that do not exist.',
      '',
    ),
    ('Harbour before dawn', 48, 'Ropes, gulls and one distant engine.', ''),
  ],
  's9': [
    (
      'The Cartographer\'s Wife',
      58,
      'Amir calls it a masterpiece. Guest reader June Pell stopped at page ninety, twice.',
      'Without spoilers/Page ninety/The ending/Verdict',
    ),
    (
      'Winter Rooms',
      54,
      'A quiet novel about a loud family.',
      'Without spoilers/The dinner/The ending/Verdict',
    ),
    (
      'Salt Roads',
      61,
      'Eight hundred pages of trade routes. Someone had to love it.',
      'Without spoilers/Camels/The ending/Verdict',
    ),
  ],
  's10': [
    (
      'The blackbird at junction nine',
      21,
      'He sings over the lorries by starting at four in the morning.',
      'Four a.m./Louder than lorries/Name that bird',
    ),
    (
      'Swifts, briefly',
      18,
      'They are here for twelve weeks. This episode is short, too.',
      'Arrival/Name that bird',
    ),
    (
      'An owl in the car park',
      24,
      'Level four, bay 212.',
      'Level four/Rats/Name that bird',
    ),
  ],
};

/// Days between episodes, and days since the latest one.
const _rhythm = {
  's1': (7, 0),
  's2': (7, 2),
  's3': (7, 3),
  's4': (14, 5),
  's5': (7, 4),
  's6': (7, 1),
  's7': (7, 6),
  's8': (1, 0),
  's9': (30, 11),
  's10': (7, 3),
};

final List<Json> episodeSeed = [
  for (final MapEntry(key: show, value: list) in _episodes.entries)
    for (final (i, (title, minutes, notes, chapters)) in list.indexed)
      {
        'id': '${show}e$i',
        'showId': show,
        'title': title,
        'notes': notes,
        'seconds': minutes * 60 + (i * 17 + minutes) % 60,
        'number': list.length * 9 + show.length - i,
        'publishedAt': DateTime.now()
            .subtract(
              Duration(
                days: _rhythm[show]!.$2 + _rhythm[show]!.$1 * i,
                hours: 3,
              ),
            )
            .toIso8601String(),
        'chapters': _chapters(chapters, minutes),
      },
];

/// Spreads chapters over the episode: a short opening, then even parts.
List<Json> _chapters(String titles, int minutes) {
  if (titles.isEmpty) return const [];
  final names = titles.split('/');
  const opening = 95;
  final part = (minutes * 60 - opening) ~/ names.length;
  return [
    for (final (i, name) in names.indexed)
      {'title': name, 'start': i == 0 ? 0 : opening + part * i},
  ];
}

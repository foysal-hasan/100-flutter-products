import 'package:newswire/core/core.dart';

import 'article_record.dart';

/// Technology, culture and sport desks.
final List<Json> featuresSeed = [
  articleRecord(
    id: 4,
    hoursAgo: 7,
    category: 'technology',
    author: 'Aiko Lindqvist',
    place: 'Upper Tarn',
    topics: ['Internet', 'Cities'],
    saved: true,
    headline: 'The village that built its own mobile network',
    summary:
        'Tired of waiting for a signal, 340 residents of Upper Tarn did it themselves.',
    keyPoints: [
      'The mast cost less than a used tractor',
      'Calls inside the valley are free',
      'Three neighbouring valleys want the plans',
    ],
    body: '''
The mast stands behind the cricket pavilion, painted the same green as the sight screen.

For nine years the residents of Upper Tarn had filled in coverage surveys. Each time an operator replied that the valley was too deep, the houses too few and the sheep, presumably, unlikely to subscribe.

Volunteers dug the trenches, a retired engineer configured the radios, and the school hosts the servers in a cupboard that once held gym mats. The equipment cost less than a used tractor, and most of it was bought second-hand from a festival.

Calls inside the valley are free. A shared link over the ridge carries everything else, and when it fails, as it did for two days in November, neighbours can still ring one another and the doctor.

"The first call I made was to my sister, who lives next door," said postwoman Greta Holm. "She told me to stop shouting."

Three neighbouring valleys have now asked for the plans. The volunteers have written them up in forty pages, with a chapter on sheep.''',
  ),
  articleRecord(
    id: 10,
    hoursAgo: 38,
    category: 'technology',
    author: 'Aiko Lindqvist',
    place: 'Lab test',
    topics: ['Gadgets', 'Language'],
    headline: 'A pocket translator that knows when to stay silent',
    summary: 'Its makers say the pauses matter as much as the words.',
    keyPoints: [
      'It waits for the pitch drop that ends a thought',
      'Markets: excellent. Family dinners: poor',
    ],
    body: '''
Most translation gadgets speak too soon. The Murmur waits, listening for the small drop in pitch that ends a thought.

In our test it handled a crowded market well, and a family dinner badly. When three people talked at once it chose the loudest, which at that table was a mistake.

Everything is processed on the device, so nothing is sent away. The battery lasts for about five hours of talk, or one long wedding.''',
  ),
  articleRecord(
    id: 19,
    hoursAgo: 11,
    category: 'technology',
    author: 'Ravi Castellan',
    place: 'Aldermere',
    topics: ['Internet', 'Privacy'],
    headline: 'City library offers visitors an hour with nobody watching',
    summary:
        'The reading room\'s new computers keep no history, no accounts and no logs.',
    keyPoints: [
      'Machines wipe themselves between visitors',
      'Bookings are made with a numbered token',
    ],
    body: '''
There are six desks, six lamps and six computers that forget everything.

The Aldermere library says demand for the "quiet machines" has surprised it. Some visitors look up medical symptoms, others apply for jobs, and one teenager has been writing a novel she stores on a memory stick shaped like a duck.

Each machine wipes itself when the lamp is switched off. "Libraries have always known how to keep a secret," said head librarian Noor Hadley. "We just had to teach the computers."''',
  ),
  articleRecord(
    id: 20,
    hoursAgo: 144,
    category: 'technology',
    author: 'Ravi Castellan',
    place: 'Kestrel Delta',
    topics: ['Energy', 'Climate'],
    headline: 'Old lift shafts are being turned into batteries',
    summary:
        'Engineers raise a weight when power is cheap and lower it when the city wakes.',
    keyPoints: [
      'One tower stores enough for 60 homes overnight',
      'The parts are standard lift components',
    ],
    body: '''
At two in the morning, when wind power is plentiful, a nineteen-tonne block climbs the unused shaft of Harrow Tower. At seven it comes down again and boils the city's kettles.

One tower stores enough for sixty homes overnight. The city has forty empty shafts, and the parts can be ordered from any lift catalogue.''',
  ),
  articleRecord(
    id: 5,
    hoursAgo: 10,
    category: 'culture',
    author: 'Beatriz Sorel',
    place: 'Velmora',
    topics: ['Music', 'History'],
    headline: 'A lost opera is heard again after 180 years',
    summary: 'The score of The Glass Orchard was found inside a piano stool.',
    keyPoints: [
      'Restorers worked for three years on missing pages',
      'It runs for twelve nights, then tours small towns',
    ],
    body: '''
The first note belongs to a single oboe, and on Thursday nobody in the hall seemed to breathe while it sounded.

The score surfaced at a house clearance, folded inside the seat of a piano stool that sold for eleven crowns. The buyer wanted the stool. He almost threw the paper away.

Restorers spent three years reconstructing missing pages from letters and a stagehand's diary. Where nothing survived, conductor Anselm Roe left silence, and the singers simply stand still.

Those gaps turned out to be the most moving part of the evening. In the third act a mother searches an orchard for a voice, and for forty seconds the orchestra has nothing to give her.

The production runs for twelve nights before touring to smaller towns, as the composer had wished.''',
  ),
  articleRecord(
    id: 11,
    hoursAgo: 50,
    category: 'culture',
    author: 'Beatriz Sorel',
    place: 'Port Hallow',
    topics: ['Books'],
    headline: 'The library where the readers write the endings',
    summary: 'Every borrower may add one page to a shelf of unfinished novels.',
    keyPoints: [
      'One page each, in ink',
      'One detective story now has four murderers',
    ],
    body: '''
The rules are pinned above the shelf: one page, in ink, and no killing characters without a good reason.

Some books have passed through seventy hands. One detective story now has four murderers, two of whom are married to each other.

Librarians say the shelf is their most borrowed, and that people return those books early.''',
  ),
  articleRecord(
    id: 21,
    hoursAgo: 17,
    category: 'culture',
    author: 'Ines Halloran',
    place: 'Aldermere',
    topics: ['Food', 'History'],
    headline: 'The noodle shop that has not changed its soup since 1931',
    summary:
        'The pot has never been emptied. The recipe has never been written down.',
    keyPoints: [
      'The broth is topped up every night',
      'Four generations have worked the counter',
    ],
    body: '''
The pot is older than anyone who eats from it. Each night the Tamsin family tops it up, and each morning it is still warm.

During the great blackout they kept it going over a coal brazier in the yard. When the shop moved across the street in 1974, two cousins carried the pot while a policeman stopped the traffic.

Ask what is in it and Yun Tamsin, 68, will tell you everything except one ingredient. "My daughter knows," she says. The daughter, wiping down the counter, shakes her head.''',
  ),
  articleRecord(
    id: 22,
    hoursAgo: 168,
    category: 'culture',
    author: 'Ines Halloran',
    place: 'Senn',
    topics: ['Books', 'Language'],
    headline: 'An island dictionary adds its first new word in forty years',
    summary: 'It means the light left in a window for someone who is late.',
    keyPoints: ['The word is "elvane"', 'Schoolchildren proposed it'],
    body: '''
The word is elvane, and it was proposed by a class of nine-year-olds.

The keepers of the Senn dictionary meet once a year, and for four decades they have declined every suggestion. This one passed in eleven minutes. "We all already knew it," said the chair. "We only lacked the word."''',
  ),
  articleRecord(
    id: 6,
    hoursAgo: 13,
    category: 'sport',
    author: 'Callum Adeyemi',
    place: 'Port Hallow',
    topics: ['Football'],
    headline: 'Rank outsiders Port Hallow lift the cup in extra time',
    summary:
        'A part-time goalkeeper saved two late chances before an unlikely winner.',
    keyPoints: [
      'Port Hallow 2, Aldermere City 1 after extra time',
      'Goalkeeper Dev Marlowe teaches geography',
    ],
    body: '''
Port Hallow had never been past the third round. On Saturday they ran a lap of honour in borrowed boots.

Goalkeeper Dev Marlowe, who teaches geography during the week, turned away two shots in the final minutes. His pupils had made a banner of the world's highest walls and placed him second.

The winner came from a corner that looked overhit until the wind caught it. Defender Luca Brandt admitted he had been aiming for the far post. "Write that I meant it," he said.

The town council has declared Monday a holiday for the schools. Marlowe says there will still be homework.''',
  ),
  articleRecord(
    id: 12,
    hoursAgo: 58,
    category: 'sport',
    author: 'Callum Adeyemi',
    place: 'Mount Ardent',
    topics: ['Running'],
    headline: 'At 71, Rosa Lind completes her fiftieth mountain marathon',
    summary:
        'She finished in the dark, and stopped to help another runner on the way.',
    keyPoints: [
      'Her first Ardent marathon was in 1976',
      'She has already re-entered',
    ],
    body: '''
Lind crossed the line at 9.42 in the evening with a head torch and a borrowed jacket. She had given her own to a runner with a twisted ankle.

Asked whether she would return next year, she laughed. "I have already paid the entry fee."''',
  ),
  articleRecord(
    id: 23,
    hoursAgo: 22,
    category: 'sport',
    author: 'Sana Whitlock',
    place: 'Lake Orla',
    topics: ['Rowing', 'Oceans'],
    headline: 'Rowers find the fastest lane is the one nobody wanted',
    summary: 'Weeds were cleared from lane six by a pair of hungry swans.',
    keyPoints: [
      'Lane six won four finals out of five',
      'Officials will redraw lanes next season',
    ],
    body: '''
Crews used to groan when they drew lane six. This weekend they cheered.

For years the lane slowed boats with weed. Then a pair of swans settled beside the boathouse and ate it clear. Lane six won four of the five finals, and coaches began offering to swap.

Officials will redraw the course next season. The swans, a spokesperson confirmed, are not eligible for a medal.''',
  ),
  articleRecord(
    id: 24,
    hoursAgo: 192,
    category: 'sport',
    author: 'Sana Whitlock',
    place: 'Norrland',
    topics: ['Cycling', 'Transport'],
    headline: 'The slow race that only the best cyclists can win',
    summary:
        'Last across the line takes the trophy. Put a foot down and you are out.',
    keyPoints: [
      'The course is 30 metres long',
      'The record is just over five minutes',
    ],
    body: '''
The course is thirty metres long, and the winner needed five minutes and eleven seconds to finish it.

Balance races began as a joke at the end of a serious meeting. This year they sold more tickets than the sprint. Champion Oda Reim practises in her kitchen, "between the table and the dog".''',
  ),
];

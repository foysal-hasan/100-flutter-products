import 'package:newswire/core/core.dart';

import 'article_record.dart';

/// World, business and science desks.
final List<Json> newsSeed = [
  articleRecord(
    id: 1,
    hoursAgo: 1,
    category: 'world',
    author: 'Mara Ellison',
    place: 'Velmora',
    topics: ['Cities', 'Transport'],
    saved: true,
    headline: 'Harbour city of Velmora votes to ban cars from its old quarter',
    summary:
        'After a decade of debate, residents backed the plan by a clear margin.',
    keyPoints: [
      '61% voted to close the old quarter to private traffic',
      'Deliveries stay legal before 9 am',
      'Three electric tram loops start next spring',
    ],
    body: '''
Church bells rang at dusk as the count was read aloud on the steps of the old customs house. Sixty-one per cent of voters supported closing the quarter to private traffic by next spring, on a turnout the city clerk called the highest for any local ballot since records began.

"We have been arguing about this since my daughter was in a pram," said Ilse Caron, who runs a bakery on Lantern Street. "She voted today."

Deliveries will be allowed before nine in the morning, and a loop of small electric trams will serve the hill. Residents with limited mobility keep their access permits, and a fleet of twelve free shuttles will run from the ring road until midnight.

Traders remain divided. The association of quayside restaurants campaigned against the measure, warning that evening trade depends on visitors who arrive by car. Several opponents said after the count that they would now work with the council on the timetable.

The city has set aside four million crowns for paving, trees and drainage. The first streets close in March, and the council will publish air quality readings every week so that both sides can judge the result for themselves.''',
  ),
  articleRecord(
    id: 7,
    hoursAgo: 20,
    category: 'world',
    author: 'Mara Ellison',
    place: 'Senn Rock',
    topics: ['Diplomacy', 'Oceans'],
    headline: 'Two rival islands agree to share one lighthouse',
    summary:
        'The beam will be operated by alternating crews under a new accord.',
    keyPoints: [
      'The accord ends a sixty-year dispute over Senn Rock',
      'Crews rotate on the first of every month',
    ],
    body: '''
For sixty years the islands of Senn and Orla each claimed the rock between them. The new agreement gives it to neither.

Crews will change on the first of every month, and the logbook will be kept in both languages. Fishing rights in the surrounding water, long the real source of the quarrel, will be settled by a joint panel of skippers.

"The light never cared whose hand was on the switch," said Orla's harbourmaster, Edda Voss, who began her career on the rock as a relief keeper.''',
  ),
  articleRecord(
    id: 13,
    hoursAgo: 4,
    category: 'world',
    author: 'Jonah Barrow',
    place: 'Kestrel Delta',
    topics: ['Climate', 'Cities'],
    breaking: true,
    headline:
        'Kestrel Delta opens storm gates early as river nears record level',
    summary:
        'Engineers brought the opening forward by nine hours to protect low-lying districts.',
    keyPoints: [
      'The river stood 40 cm below its record at noon',
      '2,300 people have moved to higher ground',
      'The peak is expected shortly after midnight',
    ],
    body: '''
The four steel gates at the mouth of the Kestrel swung open just after ten this morning, nine hours ahead of schedule, sending a brown rush of water toward the marshes instead of the city.

Chief engineer Halima Oduya said the decision was made when upstream gauges rose faster than any model had predicted. "Waiting for certainty is also a choice, and it was the worse one," she told reporters.

About 2,300 people in the eastern districts moved to schools and sports halls overnight. Local bakeries kept their ovens running, and a tennis club turned its indoor courts into a dormitory for families with small children.

The marshes were restored six years ago for exactly this purpose. Ecologists say the flood will carry fresh sediment to reed beds that had begun to sink.''',
  ),
  articleRecord(
    id: 14,
    hoursAgo: 74,
    category: 'world',
    author: 'Jonah Barrow',
    place: 'Upper Sarn',
    topics: ['Transport'],
    headline:
        'The last night train to Sarn gets a reprieve from its passengers',
    summary:
        'A cooperative of regular travellers raised enough to run the sleeper for two years.',
    keyPoints: [
      '4,100 passengers bought shares in the cooperative',
      'Winter services resume in the first week of January',
    ],
    body: '''
The sleeper to Upper Sarn was due to make its final run on Sunday. Instead it will leave with new owners: the people in its bunks.

A cooperative of 4,100 regular passengers has raised enough to lease the seven carriages for two years. Many are nurses and seasonal workers for whom the overnight journey saves a day of lost wages.

The operator had said the line could not pay. The cooperative thinks it can, with a simpler timetable, a proper breakfast and fewer empty seats on Tuesdays.''',
  ),
  articleRecord(
    id: 3,
    hoursAgo: 5,
    category: 'business',
    author: 'Tomas Reuel',
    place: 'Norrland',
    topics: ['Work', 'Transport'],
    headline:
        'Bicycle maker Norrland & Finch returns to profit after bold repair pledge',
    summary:
        'Free lifetime servicing was meant to be a marketing stunt. It became the business.',
    keyPoints: [
      'First annual profit in four years',
      'Repairs bring in a third of new sales',
      'Two more workshops open in the spring',
    ],
    body: '''
Two years ago the company was weeks from closing. Then it promised to repair any frame it had ever sold.

Queues formed outside its workshops, and many visitors left with new wheels, lights and, often, a second bicycle. A third of new sales now begin with a repair ticket, according to accounts published on Monday.

Chief executive Petra Finch said the lesson was simple. "People do not want a new thing. They want a thing that lasts."

Analysts are more cautious. The pledge becomes more expensive each year as older frames return, and a rival has already announced a similar offer. Finch says her mechanics have become her best sales staff, and that she would rather pay them than an advertising agency.''',
  ),
  articleRecord(
    id: 9,
    hoursAgo: 30,
    category: 'business',
    author: 'Tomas Reuel',
    place: 'Aldermere',
    topics: ['Work'],
    headline: 'Four-day week trial ends, and nobody wants to go back',
    summary:
        'Thirty-two firms took part. Thirty will keep the shorter schedule.',
    keyPoints: [
      '30 of 32 firms keep the four-day week',
      'Sick days fell by a third',
    ],
    body: '''
Output held steady across most of the group, while sick days fell by a third.

The two companies that withdrew, both in logistics, said customers expected cover on Fridays. One is now testing a rota in which each driver chooses a different day.

The most common surprise, managers said, was how many meetings turned out to be optional. One accounting firm cancelled every recurring appointment on the first morning and reinstated only four.''',
  ),
  articleRecord(
    id: 15,
    hoursAgo: 9,
    category: 'business',
    author: 'Priya Venn',
    place: 'Port Hallow',
    topics: ['Oceans', 'Energy'],
    headline: 'A shipping line bets its next decade on sails',
    summary:
        'Calloway Lines will fit folding wing sails to eleven cargo ships by 2030.',
    keyPoints: [
      'Sails cut fuel use by 18% in a year of trials',
      'Eleven ships will be converted',
      'The wings fold flat to pass under bridges',
    ],
    body: '''
From the quay the Marguerite looks like any other cargo ship. Then four white wings rise from her deck, turn a few degrees, and the engine note drops to a murmur.

Calloway Lines said on Tuesday that it will convert eleven ships after a year of trials in which the folding sails reduced fuel use by 18 per cent. The work will cost 90 million crowns, most of it lent by pension funds.

Captain Ruben Aas was sceptical. "I have spent thirty years being told about the future," he said. "This is the first time it has made the ship quieter."

The sails are controlled by software that reads wind sensors along the hull, but the crew can furl them by hand. Insurers insisted on that.''',
  ),
  articleRecord(
    id: 16,
    hoursAgo: 98,
    category: 'business',
    author: 'Priya Venn',
    place: 'Aldermere',
    topics: ['Food', 'Work'],
    headline: 'The corner shop that became its suppliers\' bank',
    summary:
        'By paying growers on delivery, one grocer built a network larger rivals envy.',
    keyPoints: [
      'Growers are paid the same day',
      '46 farms now sell to the shop first',
    ],
    body: '''
Large buyers pay farmers in ninety days. Amara Quist pays before the crates are empty.

Her grocery on Aldermere's Mill Road started the practice to help one tomato grower through a bad spring. Word spread, and 46 farms now offer her their best produce first.

"It is not charity," Quist said. "I get the good strawberries."''',
  ),
  articleRecord(
    id: 2,
    hoursAgo: 3,
    category: 'science',
    author: 'Dr. Owen Pryce',
    place: 'Aboard the Calder',
    topics: ['Oceans', 'Wildlife'],
    headline: 'Deep-sea survey finds a reef that glows in three colours',
    summary:
        'Researchers aboard the Calder say the coral may use light to share nutrients.',
    keyPoints: [
      'The reef lies 900 metres down and runs for 4 km',
      'Neighbouring colonies pulse in sequence',
      'A second expedition leaves in May',
    ],
    body: '''
At nine hundred metres the pilots switched off the lamps, and the sea floor answered in green, amber and violet.

The team spent eleven days mapping the reef, which stretches for four kilometres along an unnamed ridge. Samples suggest that neighbouring colonies pulse in sequence, as if passing a message along a line.

One hypothesis is that the glow attracts tiny crustaceans whose waste feeds the coral. Another is that light synchronises spawning in a place where the moon cannot be seen. The team is careful to say that it does not know.

"We went down expecting mud," said expedition lead Sunniva Hale. "I would like to be wrong this pleasantly again."

The findings are preliminary, and a second expedition is planned to test whether the rhythm changes with temperature. Until then the ridge has been given a provisional name: the Lantern Shelf.''',
  ),
  articleRecord(
    id: 8,
    hoursAgo: 26,
    category: 'science',
    author: 'Dr. Owen Pryce',
    place: 'Aldermere',
    topics: ['Wildlife', 'Cities'],
    headline: 'Why urban foxes are getting better at crossing the road',
    summary:
        'A five-year camera study suggests cubs learn traffic patterns from their mothers.',
    keyPoints: [
      '9,000 crossings were logged in four towns',
      'Near misses fell by a third in five years',
    ],
    body: '''
The footage shows a vixen pausing at the kerb, then nudging a cub back with her shoulder.

Researchers logged nine thousand crossings in four towns and found near misses had fallen by a third. Cubs raised beside main roads waited longer than cubs from the parks, which suggests the skill is taught rather than inherited.

Quiet electric vehicles, they warn, could undo some of that progress.''',
  ),
  articleRecord(
    id: 17,
    hoursAgo: 15,
    category: 'science',
    author: 'Lena Osei',
    place: 'Mount Ardent',
    topics: ['Climate', 'Space'],
    headline: 'Telescope on Mount Ardent sees rain on a world of molten rock',
    summary:
        'The droplets are liquid iron, and they fall only on the side that faces night.',
    keyPoints: [
      'The planet orbits its star every 31 hours',
      'Iron evaporates by day and condenses at dusk',
    ],
    body: '''
Every evening, somewhere along the edge between day and night, it rains iron.

The planet circles its star in 31 hours and keeps one face permanently lit. On that side metal boils into the air. Winds carry it into the dark, where it condenses and falls.

Astronomers at Mount Ardent spotted the signal as a missing line in the spectrum: iron vapour present at dusk and absent at dawn. "The simplest explanation was the strangest one," said astronomer Kofi Lindahl.''',
  ),
  articleRecord(
    id: 18,
    hoursAgo: 120,
    category: 'science',
    author: 'Lena Osei',
    place: 'Tarn Valley',
    topics: ['Food', 'Climate'],
    headline: 'A forgotten barley survives the drought that beat its cousins',
    summary: 'The seeds came from a jar in a village school museum.',
    keyPoints: [
      'Yields held at 80% with half the usual rain',
      'Seed will be shared freely with growers',
    ],
    body: '''
The jar had stood between a stuffed owl and a map of the empire. Its label read "Tarn long-ear, 1911".

Eleven of its two hundred grains sprouted. Four seasons later their descendants kept four fifths of a normal yield on half the usual rain, while three modern varieties in the next plot withered.

The institute will share the seed freely, on one condition: growers must save some and send a jar back to the school.''',
  ),
];

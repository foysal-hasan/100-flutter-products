import 'package:pageturner/core/core.dart';

import 'novel_seed.dart';
import 'story_seed.dart';

/// Title, author, genre, year, colour, motif, in library, community rating and
/// blurb. The index is the number in the book's id.
const _books = [
  (
    'The Tidekeeper',
    'Orla Venn',
    'Fantasy',
    2021,
    0xFF1F5F7A,
    'lighthouse',
    true,
    4.6,
    'Every tide has to be written down by somebody. Maren opens a door she has walked past for eleven years and inherits the ledger, the lamp and the sea\'s oldest debt.',
  ),
  (
    'A House of Small Clocks',
    'Edmund Farrow',
    'Fantasy',
    2018,
    0xFF7A3E1D,
    'clock',
    true,
    4.4,
    'In a shop where no two clocks agree, an apprentice learns what becomes of the hours people give away.',
  ),
  (
    'Winter Orchard',
    'Lena Sorrel',
    'Literary',
    2023,
    0xFF4A6B4F,
    'tree',
    true,
    4.2,
    'Forty-one feuding apple trees, one badly mended wall and a graft that should not take.',
  ),
  (
    'The Cartographer\'s Son',
    'Idris Kane',
    'Fantasy',
    2020,
    0xFF8A6D1F,
    'map',
    true,
    4.3,
    'A boy draws a house in the only blank on his father\'s map. Then it writes back.',
  ),
  (
    'Letters from Platform Nine',
    'Cora Whitlock',
    'Literary',
    2022,
    0xFF7B2D43,
    'train',
    true,
    4.5,
    'A station with eight platforms keeps receiving post for the ninth.',
  ),
  (
    'Salt and Thunder',
    'Marek Dole',
    'Adventure',
    2019,
    0xFF34406B,
    'storm',
    false,
    4.1,
    'Captain Ives does not believe in storms. There is one in her hold, and it is asleep.',
  ),
  (
    'The Patient Gardener',
    'Wren Abara',
    'Literary',
    2024,
    0xFF55752F,
    'leaf',
    false,
    4.7,
    'A retired teacher moves into a dead glasshouse in order to be left alone. It does not work.',
  ),
  (
    'Nobody Leaves Merrow',
    'Silas Grey',
    'Mystery',
    2022,
    0xFF3D3D4E,
    'inn',
    true,
    4.0,
    'Two men have vanished from a village of nine houses. Everybody is being very kind about it.',
  ),
  (
    'Blue Hour Bakery',
    'Noemi Hart',
    'Literary',
    2025,
    0xFF2F4F8F,
    'bread',
    false,
    4.6,
    'At ten to five each morning, a gloved hand comes through the letter box.',
  ),
  (
    'The Last Ferry North',
    'Aksel Rune',
    'Adventure',
    2024,
    0xFF2F6F73,
    'ferry',
    false,
    4.4,
    'On her final crossing, a ferry pilot turns the wheel a little to the left.',
  ),
];

final List<Json> catalogSeed = [
  for (final (i, b) in _books.indexed)
    {
      'id': 'b$i',
      'title': b.$1,
      'author': b.$2,
      'genre': b.$3,
      'year': b.$4,
      'color': b.$5,
      'motif': b.$6,
      'isInLibrary': b.$7,
      'communityStars': b.$8,
      'blurb': b.$9,
      'stars': i == 3 ? 5 : 0,
      'review': i == 3 ? 'The letter made me gasp on a crowded bus.' : '',
      'chapters': [
        for (final chapter in (novelSeed['b$i'] ?? storySeed['b$i'])!)
          () {
            final text = chapter.trim();
            final split = text.indexOf('\n');
            return {
              'title': text.substring(0, split),
              'text': text.substring(split + 1),
            };
          }(),
      ],
    },
];

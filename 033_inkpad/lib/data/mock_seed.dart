import 'package:inkpad/core/core.dart';

import 'mock_journal.dart';
import 'mock_notes.dart';

final MockSeed mockSeed = {
  'notes': [...mockNotes, ...mockJournal],
  'notebooks': [
    {
      'id': 'nb1',
      'name': 'Work',
      'color': 0xFF2563EB,
      'description': 'Meetings, plans and the talk in March',
    },
    {
      'id': 'nb2',
      'name': 'Kitchen',
      'color': 0xFFEA580C,
      'description': 'Recipes that worked, and why',
    },
    {
      'id': 'nb3',
      'name': 'Travel',
      'color': 0xFF0D9488,
      'description': 'Places, routes and packing lists',
    },
    {
      'id': 'nb4',
      'name': 'Bookshelf',
      'color': 0xFF7C3AED,
      'description': 'Reading list and highlights',
    },
  ],
  'templates': [
    {
      'id': 'tp1',
      'name': 'Meeting notes',
      'color': 'sky',
      'body':
          '## Attendees\n- \n\n## Decisions\n- \n\n## Next steps\n- [ ] \n- [ ] ',
    },
    {
      'id': 'tp2',
      'name': 'Recipe',
      'color': 'peach',
      'body':
          '**Serves** 2, **ready in** 30 min\n\n## Ingredients\n- [ ] \n\n## Method\n1. \n\n> What to change next time',
    },
    {
      'id': 'tp3',
      'name': 'Weekly review',
      'color': 'mint',
      'body':
          'Week ending {weekday}, {date}\n\n## Went well\n- \n\n## Got in the way\n- \n\n## Next week\n- [ ] ',
    },
    {
      'id': 'tp4',
      'name': 'Book summary',
      'color': 'lilac',
      'body':
          '*Author*\n\n## In one sentence\n\n## Three ideas\n1. \n2. \n3. \n\n## Quotes\n> ',
    },
  ],
};

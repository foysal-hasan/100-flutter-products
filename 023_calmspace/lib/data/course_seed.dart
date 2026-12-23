import 'package:calmspace/core/core.dart';

import 'seed_texts.dart';

const List<Json> guideSeed = [
  {
    'id': 'g1',
    'name': mira,
    'style': 'Breath and beginnings',
    'color': 0xFF5B7DB1,
    'bio':
        'Mira taught primary school for eleven years before she taught '
        'stillness. She keeps instructions short and silence generous.',
  },
  {
    'id': 'g2',
    'name': tomas,
    'style': 'Attention and grounding',
    'color': 0xFF4F8A8B,
    'bio':
        'A former mountain rescuer, Tomas is interested in what steadies '
        'people when things move fast.',
  },
  {
    'id': 'g3',
    'name': anouk,
    'style': 'Kindness and movement',
    'color': 0xFFB5727F,
    'bio':
        'Anouk came to practice through dance. Her sessions are warm, '
        'unhurried and often end outdoors.',
  },
  {
    'id': 'g4',
    'name': kenji,
    'style': 'Rest and sleep',
    'color': 0xFF55608F,
    'bio':
        'Kenji works nights as a ceramicist and writes for people who lie '
        'awake. His voice on the page is low and plain.',
  },
];

Json _lesson(String title, int minutes, List<String> steps) => {
  'title': title,
  'minutes': minutes,
  'steps': steps,
};

final List<Json> courseSeed = [
  {
    'id': 'c1',
    'title': 'Seven Quiet Days',
    'summary':
        'One small idea a day. By the end you have a practice that is '
        'yours, not a streak to protect.',
    'guide': mira,
    'color': 0xFF5B7DB1,
    'lessons': [
      _lesson('Sit down', 5, breathSteps),
      _lesson('Follow the breath', 6, breathSteps),
      _lesson('Meet the body', 7, bodyScanSteps),
      _lesson('When the mind wanders', 7, focusSteps),
      _lesson('Sounds come and go', 8, breathSteps),
      _lesson('A kind word', 8, kindnessSteps),
      _lesson('On your own', 10, breathSteps),
    ],
  },
  {
    'id': 'c2',
    'title': 'Sleep, Again',
    'summary': 'Five evenings that untangle bed from worry.',
    'guide': kenji,
    'color': 0xFF55608F,
    'lessons': [
      _lesson('Close the day', 8, nightSteps),
      _lesson('Lower the lights inside', 9, nightSteps),
      _lesson('Heavy and warm', 10, bodyScanSteps),
      _lesson('Awake is allowed', 10, nightSteps),
      _lesson('The last breath out', 12, nightSteps),
    ],
  },
  {
    'id': 'c3',
    'title': 'Attention at Work',
    'summary': 'Short daily drills for people with too many tabs open.',
    'guide': tomas,
    'color': 0xFF4F8A8B,
    'lessons': [
      _lesson('One tab', 4, focusSteps),
      _lesson('The pull', 5, focusSteps),
      _lesson('Between tasks', 4, breathSteps),
      _lesson('Under pressure', 6, bodyScanSteps),
    ],
  },
];

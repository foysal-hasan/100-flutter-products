import 'package:newswire/core/core.dart';

import 'article_record.dart';

Json _reporter(String name, String role, String base, String bio) => {
  'id': name,
  'role': role,
  'base': base,
  'bio': bio,
};

final List<Json> reporterSeed = [
  _reporter(
    'Mara Ellison',
    'World editor',
    'Velmora',
    'Covers coasts, borders and the people who live on them. Joined Newswire after eleven years at sea-freight gazettes.',
  ),
  _reporter(
    'Jonah Barrow',
    'World correspondent',
    'Kestrel Delta',
    'Reports on rivers, railways and the towns between them. Files most stories from a train.',
  ),
  _reporter(
    'Tomas Reuel',
    'Business editor',
    'Norrland',
    'Writes about work and the companies trying to do it differently.',
  ),
  _reporter(
    'Priya Venn',
    'Markets and trade',
    'Aldermere',
    'Follows goods from the field to the shelf, and money in the other direction.',
  ),
  _reporter(
    'Dr. Owen Pryce',
    'Science editor',
    'Aldermere',
    'A marine biologist who came for one article and stayed. Still reads tide tables for fun.',
  ),
  _reporter(
    'Lena Osei',
    'Science reporter',
    'Mount Ardent',
    'Looks up at night and down at seedlings by day.',
  ),
  _reporter(
    'Aiko Lindqvist',
    'Technology editor',
    'Upper Tarn',
    'Tests gadgets until they break, then writes about the people who mend them.',
  ),
  _reporter(
    'Ravi Castellan',
    'Technology reporter',
    'Kestrel Delta',
    'Interested in quiet infrastructure: cables, lifts, locks and libraries.',
  ),
  _reporter(
    'Beatriz Sorel',
    'Culture editor',
    'Velmora',
    'Reviews music and books. Owns three pianos, one of which works.',
  ),
  _reporter(
    'Ines Halloran',
    'Culture reporter',
    'Senn',
    'Collects recipes, dialects and other things that are never written down.',
  ),
  _reporter(
    'Callum Adeyemi',
    'Sport editor',
    'Port Hallow',
    'Believes the best stories finish outside the top three.',
  ),
  _reporter(
    'Sana Whitlock',
    'Sport reporter',
    'Lake Orla',
    'Former rower. Covers anything with a finish line.',
  ),
];

Json _update(
  int hours,
  int minutes,
  String title,
  String body, {
  bool key = false,
}) => {
  'at': seedTime(hours: hours, minutes: minutes),
  'title': title,
  'body': body,
  'isKey': key,
};

final List<Json> liveSeed = [
  {
    'id': 'live1',
    'title': 'Kestrel Delta flood watch',
    'summary':
        'The river is close to its record. Our reporters are at the gates and in the eastern districts.',
    'category': 'world',
    'isActive': true,
    'articleId': 'a13',
    'updates': [
      _update(
        0,
        8,
        'Water level steady for the first hour',
        'The gauge at Harrow Bridge has not moved since the last reading. Engineers call it encouraging, not conclusive.',
        key: true,
      ),
      _update(
        0,
        34,
        'Tram lines 2 and 5 run to the ring road only',
        'Replacement buses leave from Mill Square every ten minutes.',
      ),
      _update(
        1,
        5,
        'Tennis club opens its courts to families',
        'Volunteers have set out 140 camp beds. They ask for blankets, not food.',
      ),
      _update(
        1,
        50,
        'Forecast: peak shortly after midnight',
        'The weather service has moved the expected peak forward by two hours.',
        key: true,
      ),
      _update(
        3,
        10,
        'Gate engineer: "Waiting for certainty is also a choice"',
        'Halima Oduya explains why the opening was brought forward by nine hours.',
      ),
      _update(
        4,
        0,
        'All four storm gates are open',
        'Water is flowing into the restored marshes south of the city.',
        key: true,
      ),
    ],
  },
  {
    'id': 'live2',
    'title': 'Velmora votes: the count',
    'summary': 'How the old quarter decided to close its streets to cars.',
    'category': 'world',
    'isActive': false,
    'articleId': 'a1',
    'updates': [
      _update(
        2,
        0,
        'Final result: 61% in favour',
        'The clerk reads the count on the customs house steps.',
        key: true,
      ),
      _update(
        5,
        20,
        'Polls close with queues at two stations',
        'Everyone already in line will be allowed to vote.',
      ),
      _update(
        11,
        0,
        'Turnout passes the last mayoral election',
        'More than half of registered voters had cast a ballot by noon.',
        key: true,
      ),
    ],
  },
];

import 'package:propertypro/core/core.dart';

import '../domain/offer.dart';
import '../domain/property.dart';
import '../domain/search.dart';
import '../domain/viewing.dart';
import 'mappers.dart';
import 'seed_homes.dart';

/// [offset] days from today at [hour], moved off a Sunday.
DateTime _at(int offset, int hour) {
  final now = DateTime.now();
  final day = DateTime(now.year, now.month, now.day + offset, hour);
  return day.weekday == DateTime.sunday
      ? DateTime(day.year, day.month, day.day + (offset < 0 ? -1 : 1), hour)
      : day;
}

Viewing _viewing(
  String id,
  String home,
  String agent,
  DateTime at,
  ViewingStatus status, {
  String visitor = '',
  bool video = false,
  int stars = 0,
  String feedback = '',
}) {
  final asked = _at(-3, 10);
  final viewing = Viewing(
    id: id,
    propertyId: home,
    agentId: agent,
    at: at,
    visitor: visitor,
    isMine: visitor.isEmpty,
    isVideo: video,
    status: status,
    stars: stars,
    feedback: feedback,
  );
  final requested = viewing.logged(
    at.isBefore(asked) ? at.subtract(const Duration(days: 2)) : asked,
    visitor.isEmpty ? 'You' : visitor,
    'asked for this time',
  );
  return status == ViewingStatus.requested
      ? requested
      : requested.logged(
          requested.events.last.at.add(const Duration(hours: 3)),
          seedAgents.firstWhere((a) => a.id == agent).name,
          'confirmed the viewing',
        );
}

List<Viewing> _viewings() => [
  _viewing('v1', 'p1', 'g1', _at(1, 11), ViewingStatus.confirmed),
  _viewing('v2', 'p11', 'g2', _at(4, 15), ViewingStatus.requested, video: true),
  _viewing('v3', 'p7', 'g1', _at(-2, 16), ViewingStatus.confirmed),
  _viewing(
    'v4',
    'p3',
    'g1',
    _at(-9, 10),
    ViewingStatus.confirmed,
    stars: 3,
    feedback: 'Lovely lane, steep stairs. Kitchen darker than expected.',
  ),
  for (final (i, (home, agent, offset, hour, name)) in const [
    ('p2', 'g2', 1, 10, 'Selma Roth'),
    ('p18', 'g3', 1, 14, 'Jonah Pike'),
    ('p14', 'g1', 2, 12, 'The Alvarez family'),
    ('p12', 'g3', 2, 17, 'Bea Thornton'),
    ('p13', 'g3', 3, 9, 'Rafi Stone'),
    ('p10', 'g1', 5, 16, 'Lotte Vermeer'),
  ].indexed)
    _viewing(
      'x$i',
      home,
      agent,
      _at(offset, hour),
      i.isEven ? ViewingStatus.requested : ViewingStatus.confirmed,
      visitor: name,
    ),
];

Offer _offer(
  String id,
  String home,
  int amount,
  int hoursAgo, {
  String buyer = '',
  int deposit = 20,
  int days = 60,
  Set<Condition> conditions = const {Condition.finance, Condition.inspection},
  String message = '',
}) {
  final at = DateTime.now().subtract(Duration(hours: hoursAgo));
  return Offer(
    id: id,
    propertyId: home,
    amount: amount,
    depositPercent: deposit,
    closeDays: days,
    buyer: buyer,
    isMine: buyer.isEmpty,
    conditions: conditions,
    message: message,
    expiresAt: at.add(Offer.answerTime),
    events: [
      ListingEvent(
        at,
        buyer.isEmpty ? 'You' : buyer,
        'offered ${dollars(amount)}',
      ),
    ],
  );
}

List<Offer> _offers() {
  final now = DateTime.now();
  DateTime ago(int hours) => now.subtract(Duration(hours: hours));
  return [
    _offer(
      'o1',
      'p7',
      698000,
      40,
      message: 'We loved the light on the top floor and can move quickly.',
    ).counterWith(719000, 'Dana Whitlock', ago(18)),
    _offer(
      'o2',
      'p9',
      420000,
      400,
    ).close(OfferStatus.declined, 'Petra Lund', ago(380)),
    _offer(
      'o3',
      'p7',
      705000,
      30,
      buyer: 'Bea Thornton',
      deposit: 35,
      days: 45,
      conditions: const {Condition.inspection},
    ),
    _offer('o4', 'p2', 525000, 20, buyer: 'Selma Roth'),
    _offer(
      'o5',
      'p2',
      538000,
      9,
      buyer: 'Jonah Pike',
      deposit: 50,
      days: 30,
      conditions: const {},
      message: 'Cash for half, no conditions, flexible on the date.',
    ),
    _offer(
      'o6',
      'p17',
      1250000,
      55,
      buyer: 'The Alvarez family',
      conditions: const {...Condition.values},
    ),
    _offer(
      'o7',
      'p5',
      1215000,
      150,
      buyer: 'Rafi Stone',
    ).close(OfferStatus.accepted, 'Miles Okafor', ago(120)),
  ];
}

MockSeed get mockSeed {
  final now = DateTime.now();
  return {
    'properties': seedHomes().map(propertyToJson).toList(),
    'agents': seedAgents.map(agentToJson).toList(),
    'saved': [
      for (final (id, days, note) in const [
        ('p1', 20, 'Ask about the school catchment and the boiler age.'),
        ('p7', 10, ''),
        ('p16', 15, 'Balcony faces east. Check the fee increase.'),
        ('p18', 5, ''),
      ])
        savedHomeToJson(
          SavedHome(
            id: id,
            savedAt: now.subtract(Duration(days: days)),
            note: note,
          ),
        ),
    ],
    'searches': [
      searchToJson(
        SavedSearch(
          id: 's1',
          name: 'Family homes under 1M',
          filter: const HomeFilter(minBeds: 4, maxPrice: 1000000),
          checkedAt: now.subtract(const Duration(days: 7)),
        ),
      ),
      searchToJson(
        SavedSearch(
          id: 's2',
          name: 'Quayside flats',
          filter: const HomeFilter(
            types: {PropertyType.apartment, PropertyType.loft},
            areas: {'Quayside'},
          ),
          checkedAt: now.subtract(const Duration(days: 4)),
        ),
      ),
    ],
    'viewings': _viewings().map(viewingToJson).toList(),
    'offers': _offers().map(offerToJson).toList(),
  };
}

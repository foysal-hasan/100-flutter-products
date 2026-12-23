import 'package:railmate/core/core.dart';

import '../domain/fares.dart';
import '../domain/journey.dart';
import '../domain/live.dart';
import '../domain/network.dart';
import '../domain/ticket.dart';
import 'mappers.dart';
import 'seed_network.dart';

DateTime _day(int offset) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset);
}

final _places = {for (final j in seedStations) j['id']!: stationFromJson(j)};

RailTicket _ticket(
  String id,
  String from,
  String to,
  DateTime date,
  int after, {
  FareType type = FareType.offPeak,
  CoachClass coach = CoachClass.standard,
  int adults = 1,
  int children = 0,
  int seat = 14,
  bool isRefunded = false,
  Train? train,
  String? passId,
}) {
  final journey = train != null
      ? Journey([JourneyLeg(train: train, from: from, to: to)])
      : planJourneys(
          seedTrains,
          from: from,
          to: to,
          date: date,
          after: after,
        ).first;
  final cents = fareCents(
    km: journeyKm(journey, {
      for (final MapEntry(:key, :value) in _places.entries) '$key': value,
    }),
    type: type,
    coach: coach,
    adults: adults,
    children: children,
  );
  return RailTicket(
    id: id,
    legs: [
      for (final (i, leg) in journey.legs.indexed)
        TicketLeg(
          trainId: leg.train.id,
          from: leg.from,
          to: leg.to,
          reservation: SeatReservation(
            coach == CoachClass.first ? 'A' : const ['C', 'B'][i % 2],
            [for (var n = 0; n < adults + children; n++) seat + n],
          ),
        ),
    ],
    date: date,
    type: type,
    coach: coach,
    cents: passId == null ? cents : 0,
    passId: passId,
    boughtAt: date.subtract(const Duration(days: 6)),
    adults: adults,
    children: children,
    refundCents: isRefunded ? cents - 1000 : null,
  );
}

/// The most recent coast train that ran late enough for compensation.
RailTicket _delayed() {
  for (var day = -2; day > -26; day--) {
    for (final train in seedTrains) {
      final date = _day(day);
      if (train.runsOn(date) &&
          train.serves('northgate', 'harbour') &&
          LiveTrain.delayOf(train, date) >= 30) {
        return _ticket(
          'RT8D41K',
          'northgate',
          'harbour',
          date,
          0,
          train: train,
          type: FareType.anytime,
        );
      }
    }
  }
  return _ticket('RT8D41K', 'northgate', 'harbour', _day(-3), 600);
}

final List<Json> seedTickets = [
  for (final t in [
    _ticket('RT2M7QX', 'northgate', 'harbour', _day(1), 610, seat: 13),
    _ticket(
      'RT5K9PL',
      'millbrook',
      'skyport',
      _day(9),
      540,
      type: FareType.advance,
      adults: 2,
      children: 1,
      seat: 17,
    ),
    _ticket(
      'RT6B3WN',
      'kingsmere',
      'fenmoor',
      _day(23),
      700,
      coach: CoachClass.first,
      seat: 5,
    ),
    _delayed(),
    for (final (i, day) in const [-3, -6, -8, -13, -15, -20, -22].indexed)
      i.isEven
          ? _ticket(
              'RTP$i',
              'northgate',
              'kingsmere',
              _day(day),
              450,
              passId: 'ps1',
            )
          : _ticket(
              'RTP$i',
              'kingsmere',
              'northgate',
              _day(day),
              1020,
              passId: 'ps1',
            ),
    _ticket('RT1A2BC', 'northgate', 'southport', _day(-11), 560),
    _ticket(
      'RT1A3DE',
      'southport',
      'northgate',
      _day(-9),
      960,
      type: FareType.anytime,
    ),
    _ticket('RT4F6GH', 'northgate', 'eastwick', _day(-24), 600),
    _ticket('RT4F7JK', 'eastwick', 'northgate', _day(-24), 1120),
    _ticket(
      'RT9C5MN',
      'kingsmere',
      'skyport',
      _day(-41),
      620,
      type: FareType.advance,
    ),
    _ticket('RT9C6PQ', 'skyport', 'kingsmere', _day(-36), 1130),
    _ticket('RT3H8RS', 'northgate', 'thornbury', _day(-58), 640),
    _ticket('RT7J2TV', 'ashford', 'southport', _day(-73), 580, adults: 2),
    _ticket(
      'RT7J3WX',
      'southport',
      'ashford',
      _day(-72),
      1000,
      type: FareType.anytime,
      adults: 2,
    ),
    _ticket('RT5N4YZ', 'westfell', 'harbour', _day(-96), 620),
    _ticket(
      'RT5N5AB',
      'northgate',
      'fenmoor',
      _day(-128),
      600,
      coach: CoachClass.first,
    ),
    _ticket(
      'RT0R1CD',
      'northgate',
      'kingsmere',
      _day(-17),
      700,
      isRefunded: true,
    ),
  ])
    ticketToJson(t),
];

final List<Json> seedPasses = [
  {
    'id': 'ps1',
    'from': 'northgate',
    'to': 'kingsmere',
    'kind': 'month',
    'start': _day(-27).toIso8601String(),
    'cents': 51240,
  },
  {
    'id': 'ps2',
    'from': 'northgate',
    'to': 'kingsmere',
    'kind': 'month',
    'start': _day(-57).toIso8601String(),
    'cents': 51240,
  },
];

const List<Json> seedRoutes = [
  {
    'id': 'rt1',
    'name': 'To work',
    'from': 'northgate',
    'to': 'kingsmere',
    'minutes': 470,
    'days': [1, 2, 3, 4, 5],
  },
  {
    'id': 'rt2',
    'name': 'Back home',
    'from': 'kingsmere',
    'to': 'northgate',
    'minutes': 1040,
    'days': [1, 2, 3, 4, 5],
  },
  {
    'id': 'rt3',
    'name': 'Weekend at the bay',
    'from': 'northgate',
    'to': 'southport',
    'minutes': 555,
    'days': [6],
  },
];

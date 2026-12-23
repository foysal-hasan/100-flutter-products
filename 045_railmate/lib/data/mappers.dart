import 'package:railmate/core/core.dart';

import '../domain/fares.dart';
import '../domain/network.dart';
import '../domain/pass.dart';
import '../domain/ticket.dart';

RestRepository<Station> stationRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/stations',
  fromJson: stationFromJson,
  toJson: (s) => {
    'id': s.id,
    'name': s.name,
    'x': s.x,
    'y': s.y,
    'facilities': s.facilities,
    'label': s.label.name,
  },
);

Station stationFromJson(Json j) => Station(
  id: j['id'] as String,
  name: j['name'] as String,
  x: (j['x'] as num).toDouble(),
  y: (j['y'] as num).toDouble(),
  facilities: (j['facilities'] as List<dynamic>).cast<String>(),
  label: LabelSide.values.byName(j['label'] as String),
);

RestRepository<RailLine> lineRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/lines',
  fromJson: (j) => RailLine(
    id: j['id'] as String,
    name: j['name'] as String,
    color: j['color'] as int,
    stationIds: (j['stationIds'] as List<dynamic>).cast<String>(),
  ),
  toJson: (l) => {
    'id': l.id,
    'name': l.name,
    'color': l.color,
    'stationIds': l.stationIds,
  },
);

RestRepository<Train> trainRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/trains',
  fromJson: trainFromJson,
  toJson: trainToJson,
);

Train trainFromJson(Json j) => Train(
  id: j['id'] as String,
  name: j['name'] as String,
  lineId: j['lineId'] as String,
  weekdaysOnly: j['weekdaysOnly'] as bool,
  stops: [
    for (final s in (j['stops'] as List<dynamic>).cast<Json>())
      Stop(
        s['stationId'] as String,
        s['minutes'] as int,
        platform: s['platform'] as int,
      ),
  ],
);

Json trainToJson(Train t) => {
  'id': t.id,
  'name': t.name,
  'lineId': t.lineId,
  'weekdaysOnly': t.weekdaysOnly,
  'stops': [
    for (final s in t.stops)
      {'stationId': s.stationId, 'minutes': s.minutes, 'platform': s.platform},
  ],
};

RestRepository<RailTicket> ticketRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/tickets',
  fromJson: (j) => RailTicket(
    id: j['id'] as String,
    legs: [
      for (final l in (j['legs'] as List<dynamic>).cast<Json>())
        TicketLeg(
          trainId: l['trainId'] as String,
          from: l['from'] as String,
          to: l['to'] as String,
          reservation: l['coach'] == null
              ? null
              : SeatReservation(
                  l['coach'] as String,
                  (l['seats'] as List<dynamic>).cast<int>(),
                ),
        ),
    ],
    date: DateTime.parse(j['date'] as String),
    type: FareType.values.byName(j['type'] as String),
    coach: CoachClass.values.byName(j['coachClass'] as String),
    cents: j['cents'] as int,
    boughtAt: DateTime.parse(j['boughtAt'] as String),
    adults: j['adults'] as int,
    children: j['children'] as int,
    passId: j['passId'] as String?,
    refundCents: j['refundCents'] as int?,
    claimCents: j['claimCents'] as int?,
  ),
  toJson: ticketToJson,
);

Json ticketToJson(RailTicket t) => {
  'id': t.id,
  'legs': [
    for (final l in t.legs)
      {
        'trainId': l.trainId,
        'from': l.from,
        'to': l.to,
        'coach': l.reservation?.coach,
        'seats': l.reservation?.seats,
      },
  ],
  'date': t.date.toIso8601String(),
  'type': t.type.name,
  'coachClass': t.coach.name,
  'cents': t.cents,
  'boughtAt': t.boughtAt.toIso8601String(),
  'adults': t.adults,
  'children': t.children,
  'passId': t.passId,
  'refundCents': t.refundCents,
  'claimCents': t.claimCents,
};

RestRepository<RailPass> passRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/passes',
  fromJson: (j) => RailPass(
    id: j['id'] as String,
    from: j['from'] as String,
    to: j['to'] as String,
    kind: PassKind.values.byName(j['kind'] as String),
    start: DateTime.parse(j['start'] as String),
    cents: j['cents'] as int,
  ),
  toJson: (p) => {
    'id': p.id,
    'from': p.from,
    'to': p.to,
    'kind': p.kind.name,
    'start': p.start.toIso8601String(),
    'cents': p.cents,
  },
);

RestRepository<SavedRoute> routeRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/routes',
  fromJson: (j) => SavedRoute(
    id: j['id'] as String,
    name: j['name'] as String,
    from: j['from'] as String,
    to: j['to'] as String,
    minutes: j['minutes'] as int,
    days: (j['days'] as List<dynamic>).cast<int>().toSet(),
  ),
  toJson: (r) => {
    'id': r.id,
    'name': r.name,
    'from': r.from,
    'to': r.to,
    'minutes': r.minutes,
    'days': r.days.toList(),
  },
);

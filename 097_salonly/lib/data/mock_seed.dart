import 'package:salonly/core/core.dart';

import '../domain/catalogue.dart';
import '../domain/rewards.dart';
import '../domain/visit.dart';
import 'mappers.dart';
import 'seed_catalogue.dart';

DateTime _day(int offset, [int hour = 0, int minute = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + offset, hour, minute);
}

SalonService _service(String id) => seedServices.firstWhere((s) => s.id == id);

Artist _artist(String id) => seedArtists.firstWhere((a) => a.id == id);

/// First day from [offset], stepping by [step], when the artist works.
int _workday(String artistId, int offset, {int step = 1}) {
  var day = offset;
  while (!_artist(artistId).worksOn(_day(day))) {
    day += step;
  }
  return day;
}

Visit _visit(
  String id,
  String clientId,
  String serviceId,
  String artistId,
  DateTime start,
  VisitStatus status, {
  int tip = 0,
  List<AddOn> extras = const [],
}) {
  final service = _service(serviceId);
  final bookedAt = start.subtract(const Duration(days: 9));
  final limit = DateTime.now().subtract(const Duration(hours: 26));
  final visit = Visit(
    id: id,
    clientId: clientId,
    serviceId: serviceId,
    artistId: artistId,
    start: start,
    status: status,
    tipCents: tip,
    lines: [
      VisitLine(service.name, service.minutes, service.cents),
      for (final e in extras) VisitLine(e.name, e.minutes, e.cents),
    ],
    events: [
      VisitEvent(bookedAt.isAfter(limit) ? limit : bookedAt, 'Booked online'),
    ],
  );
  return switch (status) {
    VisitStatus.completed =>
      visit
          .copyWith(pointsEarned: pointsFor(visit, Tier.petal))
          .logged(visit.end, 'Paid at the front desk'),
    VisitStatus.cancelled => visit.logged(
      start.subtract(const Duration(days: 2)),
      'Cancelled free of charge',
    ),
    _ => visit,
  };
}

/// The guest's own history and plans.
List<Visit> _mine() {
  DateTime past(String artist, int days, int hour) =>
      _day(_workday(artist, -days, step: -1), hour);
  return [
    _visit(
      'v1',
      meId,
      's5',
      't3',
      _day(_workday('t3', 1), 11),
      VisitStatus.booked,
      extras: [_service('s5').addOns.first],
    ),
    _visit(
      'v2',
      meId,
      's8',
      't4',
      _day(_workday('t4', 9), 10),
      VisitStatus.booked,
    ),
    _visit(
      'v3',
      meId,
      's1',
      't1',
      past('t1', 12, 11),
      VisitStatus.completed,
      tip: 1000,
    ),
    _visit(
      'v4',
      meId,
      's8',
      't4',
      past('t4', 34, 10),
      VisitStatus.completed,
      tip: 1400,
    ),
    _visit(
      'v5',
      meId,
      's4',
      't1',
      past('t1', 62, 15),
      VisitStatus.completed,
      extras: [_service('s4').addOns.first],
    ),
    _visit('v6', meId, 's3', 't2', past('t2', 75, 16), VisitStatus.cancelled),
    _visit('v7', meId, 's6', 't3', past('t3', 96, 14), VisitStatus.completed),
  ];
}

/// Other guests, spread over the last four weeks and the coming one.
List<Visit> _others(List<Visit> taken) {
  final result = <Visit>[];
  final now = DateTime.now();
  for (var day = -28; day <= 6; day++) {
    for (final (index, artist) in seedArtists.indexed) {
      if (!artist.worksOn(_day(day))) continue;
      final menu = seedServices
          .where((s) => artist.categories.contains(s.category))
          .toList();
      for (var slot = 0; slot < 3; slot++) {
        final roll = (day + 40) * 7 + index * 5 + slot * 11;
        if (day != 0 && roll % 5 > 1) continue;
        final service = menu[roll % menu.length];
        final hour = [artist.opens, artist.lunch - 2, artist.lunch + 1][slot];
        final start = _day(day, hour, slot == 1 ? 30 : 0);
        final end = start.add(Duration(minutes: service.minutes));
        final lunch = _day(day, artist.lunch);
        if (slot < 2 && end.isAfter(lunch)) continue;
        final clash = [...taken, ...result].any(
          (v) =>
              v.artistId == artist.id &&
              start.isBefore(v.end) &&
              end.isAfter(v.start),
        );
        if (clash) continue;
        // Today's afternoon guests still have to pay at the front desk.
        final unpaid = day == 0 && slot == 2;
        final status = end.isBefore(now) && !unpaid
            ? (roll % 17 == 3 ? VisitStatus.noShow : VisitStatus.completed)
            : start.isBefore(now)
            ? VisitStatus.checkedIn
            : VisitStatus.booked;
        result.add(
          _visit(
            'o${result.length}',
            'c${roll % 24 + 1}',
            service.id,
            artist.id,
            start,
            status,
            tip: status == VisitStatus.completed ? roll % 4 * 300 : 0,
          ),
        );
      }
    }
  }
  return result;
}

MockSeed get mockSeed {
  final mine = _mine();
  return {
    'services': seedServices.map(serviceToJson).toList(),
    'artists': seedArtists.map(artistToJson).toList(),
    'clients': seedClients.map(clientToJson).toList(),
    'visits': [...mine, ..._others(mine)].map(visitToJson).toList(),
    'reviews': [
      for (final (i, (artist, client, service, stars, text, days))
          in seedReviews.indexed)
        reviewToJson(
          Review(
            id: 'r$i',
            artistId: artist,
            clientId: client,
            visitId: '',
            serviceName: service,
            stars: stars,
            text: text,
            at: _day(-days, 18),
          ),
        ),
    ],
    'blocks': [
      blockToJson(
        TimeBlock(
          id: 'b1',
          artistId: 't2',
          start: _day(_workday('t2', 7), 9),
          end: _day(_workday('t2', 7), 18),
          reason: 'Curl training',
        ),
      ),
    ],
    'waitlist': [
      waitlistToJson(
        WaitlistEntry(
          id: 'w1',
          serviceId: 's2',
          artistId: 't1',
          day: _day(_workday('t1', 4)),
        ),
      ),
    ],
    'giftcards': [
      giftCardToJson(
        GiftCard(
          id: 'ROSE-4821',
          cents: 5000,
          to: DemoAccount.name,
          from: 'Jules',
          message: 'Happy birthday! Take an hour for yourself.',
          boughtAt: _day(-20),
          isMine: true,
        ),
      ),
      giftCardToJson(
        GiftCard(
          id: 'MINT-7305',
          cents: 7500,
          to: DemoAccount.name,
          from: 'The Harbour team',
          message: 'Thank you for everything this year.',
          boughtAt: _day(-2),
        ),
      ),
    ],
  };
}

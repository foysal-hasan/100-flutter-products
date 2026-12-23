import 'package:salonly/core/core.dart';

import '../domain/catalogue.dart';
import '../domain/rewards.dart';
import '../domain/visit.dart';

DateTime _date(Object? value) => DateTime.parse(value! as String);

List<Json> _list(Object? value) => (value! as List<dynamic>).cast<Json>();

SalonService serviceFromJson(Json json) => SalonService(
  id: json['id'] as String,
  name: json['name'] as String,
  category: Category.values.byName(json['category'] as String),
  minutes: json['minutes'] as int,
  cents: json['cents'] as int,
  description: json['description'] as String,
  aftercare: json['aftercare'] as String,
  isActive: json['isActive'] as bool,
  addOns: [
    for (final a in _list(json['addOns']))
      AddOn(a['name'] as String, a['minutes'] as int, a['cents'] as int),
  ],
);

Json serviceToJson(SalonService s) => {
  'id': s.id,
  'name': s.name,
  'category': s.category.name,
  'minutes': s.minutes,
  'cents': s.cents,
  'description': s.description,
  'aftercare': s.aftercare,
  'isActive': s.isActive,
  'addOns': [
    for (final a in s.addOns)
      {'name': a.name, 'minutes': a.minutes, 'cents': a.cents},
  ],
};

Artist artistFromJson(Json json) => Artist(
  id: json['id'] as String,
  name: json['name'] as String,
  role: json['role'] as String,
  bio: json['bio'] as String,
  categories: [
    for (final c in json['categories'] as List<dynamic>)
      Category.values.byName(c as String),
  ],
  workdays: (json['workdays'] as List<dynamic>).cast<int>(),
  opens: json['opens'] as int,
  closes: json['closes'] as int,
  lunch: json['lunch'] as int,
  years: json['years'] as int,
);

Json artistToJson(Artist a) => {
  'id': a.id,
  'name': a.name,
  'role': a.role,
  'bio': a.bio,
  'categories': [for (final c in a.categories) c.name],
  'workdays': a.workdays,
  'opens': a.opens,
  'closes': a.closes,
  'lunch': a.lunch,
  'years': a.years,
};

Client clientFromJson(Json json) => Client(
  id: json['id'] as String,
  name: json['name'] as String,
  phone: json['phone'] as String,
  note: json['note'] as String,
);

Json clientToJson(Client c) => {
  'id': c.id,
  'name': c.name,
  'phone': c.phone,
  'note': c.note,
};

Review reviewFromJson(Json json) => Review(
  id: json['id'] as String,
  artistId: json['artistId'] as String,
  clientId: json['clientId'] as String,
  visitId: json['visitId'] as String,
  serviceName: json['serviceName'] as String,
  stars: json['stars'] as int,
  text: json['text'] as String,
  at: _date(json['at']),
);

Json reviewToJson(Review r) => {
  'id': r.id,
  'artistId': r.artistId,
  'clientId': r.clientId,
  'visitId': r.visitId,
  'serviceName': r.serviceName,
  'stars': r.stars,
  'text': r.text,
  'at': r.at.toIso8601String(),
};

Visit visitFromJson(Json json) => Visit(
  id: json['id'] as String,
  clientId: json['clientId'] as String,
  serviceId: json['serviceId'] as String,
  artistId: json['artistId'] as String,
  start: _date(json['start']),
  lines: [
    for (final l in _list(json['lines']))
      VisitLine(l['name'] as String, l['minutes'] as int, l['cents'] as int),
  ],
  status: VisitStatus.values.byName(json['status'] as String),
  pointsSpent: json['pointsSpent'] as int,
  rewardCents: json['rewardCents'] as int,
  giftCode: json['giftCode'] as String,
  giftCents: json['giftCents'] as int,
  tipCents: json['tipCents'] as int,
  feeCents: json['feeCents'] as int,
  pointsEarned: json['pointsEarned'] as int,
  note: json['note'] as String,
  events: [
    for (final e in _list(json['events']))
      VisitEvent(
        _date(e['at']),
        e['text'] as String,
        byStaff: e['byStaff'] as bool,
      ),
  ],
);

Json visitToJson(Visit v) => {
  'id': v.id,
  'clientId': v.clientId,
  'serviceId': v.serviceId,
  'artistId': v.artistId,
  'start': v.start.toIso8601String(),
  'lines': [
    for (final l in v.lines)
      {'name': l.name, 'minutes': l.minutes, 'cents': l.cents},
  ],
  'status': v.status.name,
  'pointsSpent': v.pointsSpent,
  'rewardCents': v.rewardCents,
  'giftCode': v.giftCode,
  'giftCents': v.giftCents,
  'tipCents': v.tipCents,
  'feeCents': v.feeCents,
  'pointsEarned': v.pointsEarned,
  'note': v.note,
  'events': [
    for (final e in v.events)
      {'at': e.at.toIso8601String(), 'text': e.text, 'byStaff': e.byStaff},
  ],
};

TimeBlock blockFromJson(Json json) => TimeBlock(
  id: json['id'] as String,
  artistId: json['artistId'] as String,
  start: _date(json['start']),
  end: _date(json['end']),
  reason: json['reason'] as String,
);

Json blockToJson(TimeBlock b) => {
  'id': b.id,
  'artistId': b.artistId,
  'start': b.start.toIso8601String(),
  'end': b.end.toIso8601String(),
  'reason': b.reason,
};

WaitlistEntry waitlistFromJson(Json json) => WaitlistEntry(
  id: json['id'] as String,
  serviceId: json['serviceId'] as String,
  artistId: json['artistId'] as String,
  day: _date(json['day']),
);

Json waitlistToJson(WaitlistEntry w) => {
  'id': w.id,
  'serviceId': w.serviceId,
  'artistId': w.artistId,
  'day': w.day.toIso8601String(),
};

GiftCard giftCardFromJson(Json json) => GiftCard(
  id: json['id'] as String,
  cents: json['cents'] as int,
  to: json['to'] as String,
  from: json['from'] as String,
  message: json['message'] as String,
  boughtAt: _date(json['boughtAt']),
  isMine: json['isMine'] as bool,
);

Json giftCardToJson(GiftCard g) => {
  'id': g.id,
  'cents': g.cents,
  'to': g.to,
  'from': g.from,
  'message': g.message,
  'boughtAt': g.boughtAt.toIso8601String(),
  'isMine': g.isMine,
};

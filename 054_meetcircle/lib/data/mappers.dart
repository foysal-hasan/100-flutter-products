import 'package:meetcircle/core/core.dart';

import '../domain/circle.dart';
import '../domain/meetup.dart';
import '../domain/member.dart';
import '../domain/place.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

DateTime _time(Json json, String key) => DateTime.parse(json[key] as String);

List<Json> _list(Object? value) =>
    (value as List<dynamic>? ?? const []).cast<Json>();

List<String> _strings(Object? value) =>
    (value as List<dynamic>? ?? const []).cast<String>();

Place placeFromJson(Json json) => Place(
  name: json['name'] as String,
  address: json['address'] as String,
  x: (json['x'] as num).toDouble(),
  y: (json['y'] as num).toDouble(),
);

Json placeToJson(Place p) => {
  'name': p.name,
  'address': p.address,
  'x': p.x,
  'y': p.y,
};

Member memberFromJson(Json json) => Member(
  id: json['id'] as String,
  name: json['name'] as String,
  bio: json['bio'] as String? ?? '',
  area: Area.values.byName(json['area'] as String),
  interests: [
    for (final name in _strings(json['interests']))
      Category.values.byName(name),
  ],
);

Json memberToJson(Member m) => {
  'id': m.id,
  'name': m.name,
  'bio': m.bio,
  'area': m.area.name,
  'interests': [for (final c in m.interests) c.name],
};

Rsvp _rsvpFromJson(Json json) => Rsvp(
  memberId: json['memberId'] as String,
  status: RsvpStatus.values.byName(json['status'] as String),
  at: _time(json, 'at'),
  guests: json['guests'] as int? ?? 0,
  isCheckedIn: json['isCheckedIn'] as bool? ?? false,
  promotedAt: _date(json['promotedAt']),
);

Json _rsvpToJson(Rsvp r) => {
  'memberId': r.memberId,
  'status': r.status.name,
  'at': r.at.toIso8601String(),
  'guests': r.guests,
  'isCheckedIn': r.isCheckedIn,
  'promotedAt': r.promotedAt?.toIso8601String(),
};

Meetup meetupFromJson(Json json) => Meetup(
  id: json['id'] as String,
  title: json['title'] as String,
  about: json['about'] as String,
  category: Category.values.byName(json['category'] as String),
  place: placeFromJson(json['place'] as Json),
  startsAt: _time(json, 'startsAt'),
  endsAt: _time(json, 'endsAt'),
  hostId: json['hostId'] as String,
  capacity: json['capacity'] as int,
  circleId: json['circleId'] as String?,
  priceCents: json['priceCents'] as int? ?? 0,
  closesHoursBefore: json['closesHoursBefore'] as int? ?? 0,
  rsvps: _list(json['rsvps']).map(_rsvpFromJson).toList(),
  items: [
    for (final i in _list(json['items']))
      BringItem(
        id: i['id'] as String,
        label: i['label'] as String,
        claimedBy: i['claimedBy'] as String?,
      ),
  ],
  posts: [
    for (final p in _list(json['posts']))
      EventPost(
        id: p['id'] as String,
        authorId: p['authorId'] as String,
        text: p['text'] as String,
        at: _time(p, 'at'),
        isAnnouncement: p['isAnnouncement'] as bool? ?? false,
      ),
  ],
  reviews: [
    for (final r in _list(json['reviews']))
      Review(
        by: r['by'] as String,
        stars: r['stars'] as int,
        at: _time(r, 'at'),
        text: r['text'] as String? ?? '',
      ),
  ],
  cancelReason: json['cancelReason'] as String?,
  changedAt: _date(json['changedAt']),
);

Json meetupToJson(Meetup m) => {
  'id': m.id,
  'title': m.title,
  'about': m.about,
  'category': m.category.name,
  'place': placeToJson(m.place),
  'startsAt': m.startsAt.toIso8601String(),
  'endsAt': m.endsAt.toIso8601String(),
  'hostId': m.hostId,
  'capacity': m.capacity,
  'circleId': m.circleId,
  'priceCents': m.priceCents,
  'closesHoursBefore': m.closesHoursBefore,
  'rsvps': m.rsvps.map(_rsvpToJson).toList(),
  'items': [
    for (final i in m.items)
      {'id': i.id, 'label': i.label, 'claimedBy': i.claimedBy},
  ],
  'posts': [
    for (final p in m.posts)
      {
        'id': p.id,
        'authorId': p.authorId,
        'text': p.text,
        'at': p.at.toIso8601String(),
        'isAnnouncement': p.isAnnouncement,
      },
  ],
  'reviews': [
    for (final r in m.reviews)
      {
        'by': r.by,
        'stars': r.stars,
        'at': r.at.toIso8601String(),
        'text': r.text,
      },
  ],
  'cancelReason': m.cancelReason,
  'changedAt': m.changedAt?.toIso8601String(),
};

Circle circleFromJson(Json json) => Circle(
  id: json['id'] as String,
  name: json['name'] as String,
  about: json['about'] as String,
  category: Category.values.byName(json['category'] as String),
  area: Area.values.byName(json['area'] as String),
  organizerId: json['organizerId'] as String,
  memberIds: _strings(json['memberIds']),
  requests: [
    for (final r in _list(json['requests']))
      JoinRequest(
        memberId: r['memberId'] as String,
        at: _time(r, 'at'),
        note: r['note'] as String? ?? '',
      ),
  ],
  isPrivate: json['isPrivate'] as bool? ?? false,
  question: json['question'] as String? ?? '',
);

Json circleToJson(Circle c) => {
  'id': c.id,
  'name': c.name,
  'about': c.about,
  'category': c.category.name,
  'area': c.area.name,
  'organizerId': c.organizerId,
  'memberIds': c.memberIds,
  'requests': [
    for (final r in c.requests)
      {'memberId': r.memberId, 'at': r.at.toIso8601String(), 'note': r.note},
  ],
  'isPrivate': c.isPrivate,
  'question': c.question,
};

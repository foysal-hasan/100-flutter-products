import 'package:tablevine/core/core.dart';

import '../domain/booking.dart';
import '../domain/dining_event.dart';
import '../domain/guest.dart';
import '../domain/table_alert.dart';
import '../domain/venue.dart';
import '../domain/visit.dart';

List<Json> _maps(Object? value) => (value! as List<dynamic>).cast<Json>();
List<String> _strings(Object? value) =>
    (value! as List<dynamic>).cast<String>();
DateTime _date(Object? value) => DateTime.parse(value! as String);

RestRepository<Venue> venueRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/venues',
  fromJson: _venueFromJson,
  toJson: _venueToJson,
);

Venue _venueFromJson(Json j) => Venue(
  id: j['id'] as String,
  name: j['name'] as String,
  cuisine: j['cuisine'] as String,
  area: j['area'] as String,
  about: j['about'] as String,
  chef: j['chef'] as String,
  dressCode: j['dressCode'] as String,
  rating: (j['rating'] as num).toDouble(),
  reviewCount: j['reviewCount'] as int,
  priceLevel: j['priceLevel'] as int,
  color: j['color'] as int,
  scene: j['scene'] as String,
  closedWeekdays: (j['closedWeekdays'] as List<dynamic>).cast<int>(),
  servesLunch: j['servesLunch'] as bool,
  depositPerGuest: j['depositPerGuest'] as int,
  freeCancelHours: j['freeCancelHours'] as int,
  isSaved: j['isSaved'] as bool,
  privateNote: j['privateNote'] as String,
  seating: [
    for (final a in _maps(j['seating']))
      SeatingArea(
        name: a['name'] as String,
        isOutdoor: a['isOutdoor'] as bool,
        tables: (a['tables'] as List<dynamic>).cast<int>(),
      ),
  ],
  menu: [
    for (final m in _maps(j['menu']))
      MenuHighlight(
        course: m['course'] as String,
        name: m['name'] as String,
        detail: m['detail'] as String,
        price: m['price'] as int,
      ),
  ],
  reviews: [
    for (final r in _maps(j['reviews']))
      GuestReview(
        author: r['author'] as String,
        stars: r['stars'] as int,
        daysAgo: r['daysAgo'] as int,
        text: r['text'] as String,
      ),
  ],
);

Json _venueToJson(Venue v) => {
  'id': v.id,
  'name': v.name,
  'cuisine': v.cuisine,
  'area': v.area,
  'about': v.about,
  'chef': v.chef,
  'dressCode': v.dressCode,
  'rating': v.rating,
  'reviewCount': v.reviewCount,
  'priceLevel': v.priceLevel,
  'color': v.color,
  'scene': v.scene,
  'closedWeekdays': v.closedWeekdays,
  'servesLunch': v.servesLunch,
  'depositPerGuest': v.depositPerGuest,
  'freeCancelHours': v.freeCancelHours,
  'isSaved': v.isSaved,
  'privateNote': v.privateNote,
  'seating': [
    for (final a in v.seating)
      {'name': a.name, 'isOutdoor': a.isOutdoor, 'tables': a.tables},
  ],
  'menu': [
    for (final m in v.menu)
      {
        'course': m.course,
        'name': m.name,
        'detail': m.detail,
        'price': m.price,
      },
  ],
  'reviews': [
    for (final r in v.reviews)
      {
        'author': r.author,
        'stars': r.stars,
        'daysAgo': r.daysAgo,
        'text': r.text,
      },
  ],
};

RestRepository<Booking> bookingRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/bookings',
  fromJson: (j) => Booking(
    id: j['id'] as String,
    reference: j['reference'] as String,
    venueId: j['venueId'] as String,
    venueName: j['venueName'] as String,
    at: _date(j['at']),
    minutes: j['minutes'] as int,
    party: j['party'] as int,
    area: j['area'] as String,
    createdAt: _date(j['createdAt']),
    occasion: Occasion.values.byName(j['occasion'] as String),
    note: j['note'] as String,
    guestIds: _strings(j['guestIds']),
    depositPerGuest: j['depositPerGuest'] as int,
    freeCancelHours: j['freeCancelHours'] as int,
    eventId: j['eventId'] as String?,
    eventTitle: j['eventTitle'] as String?,
    prepaid: j['prepaid'] as int,
    cancelledAt: j['cancelledAt'] == null ? null : _date(j['cancelledAt']),
    fee: j['fee'] as int,
  ),
  toJson: (b) => {
    'id': b.id,
    'reference': b.reference,
    'venueId': b.venueId,
    'venueName': b.venueName,
    'at': b.at.toIso8601String(),
    'minutes': b.minutes,
    'party': b.party,
    'area': b.area,
    'createdAt': b.createdAt.toIso8601String(),
    'occasion': b.occasion.name,
    'note': b.note,
    'guestIds': b.guestIds,
    'depositPerGuest': b.depositPerGuest,
    'freeCancelHours': b.freeCancelHours,
    'eventId': b.eventId,
    'eventTitle': b.eventTitle,
    'prepaid': b.prepaid,
    'cancelledAt': b.cancelledAt?.toIso8601String(),
    'fee': b.fee,
  },
);

RestRepository<DiningEvent> eventRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/events',
  fromJson: (j) => DiningEvent(
    id: j['id'] as String,
    venueId: j['venueId'] as String,
    title: j['title'] as String,
    summary: j['summary'] as String,
    programme: _strings(j['programme']),
    at: _date(j['at']),
    minutes: j['minutes'] as int,
    price: j['price'] as int,
    capacity: j['capacity'] as int,
    sold: j['sold'] as int,
  ),
  toJson: (e) => {
    'id': e.id,
    'venueId': e.venueId,
    'title': e.title,
    'summary': e.summary,
    'programme': e.programme,
    'at': e.at.toIso8601String(),
    'minutes': e.minutes,
    'price': e.price,
    'capacity': e.capacity,
    'sold': e.sold,
  },
);

RestRepository<Guest> guestRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/guests',
  fromJson: (j) => Guest(
    id: j['id'] as String,
    name: j['name'] as String,
    needs: _strings(j['needs']),
    note: j['note'] as String,
  ),
  toJson: (g) => {'id': g.id, 'name': g.name, 'needs': g.needs, 'note': g.note},
);

RestRepository<TableAlert> alertRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/alerts',
  fromJson: (j) => TableAlert(
    id: j['id'] as String,
    venueId: j['venueId'] as String,
    day: _date(j['day']),
    party: j['party'] as int,
    fromHour: j['fromHour'] as int,
    toHour: j['toHour'] as int,
    createdAt: _date(j['createdAt']),
  ),
  toJson: (a) => {
    'id': a.id,
    'venueId': a.venueId,
    'day': a.day.toIso8601String(),
    'party': a.party,
    'fromHour': a.fromHour,
    'toHour': a.toHour,
    'createdAt': a.createdAt.toIso8601String(),
  },
);

RestRepository<Visit> visitRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/visits',
  fromJson: (j) => Visit(
    id: j['id'] as String,
    bookingId: j['bookingId'] as String,
    venueId: j['venueId'] as String,
    at: _date(j['at']),
    party: j['party'] as int,
    stars: j['stars'] as int,
    spent: j['spent'] as int,
    bestDish: j['bestDish'] as String,
    note: j['note'] as String,
  ),
  toJson: (v) => {
    'id': v.id,
    'bookingId': v.bookingId,
    'venueId': v.venueId,
    'at': v.at.toIso8601String(),
    'party': v.party,
    'stars': v.stars,
    'spent': v.spent,
    'bestDish': v.bestDish,
    'note': v.note,
  },
);

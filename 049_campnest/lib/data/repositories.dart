import 'package:campnest/core/core.dart';

import '../domain/booking.dart';
import '../domain/packing.dart';
import '../domain/site.dart';
import '../domain/stay.dart';

StayDates _dates(Json json) =>
    StayDates(DateTime.parse(json['checkIn'] as String), json['nights'] as int);

List<String> _strings(Object? v) => (v as List<dynamic>).cast<String>();

RestRepository<Campsite> siteRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/sites',
  fromJson: (json) => Campsite(
    id: json['id'] as String,
    name: json['name'] as String,
    region: json['region'] as String,
    about: json['about'] as String,
    priceCents: json['priceCents'] as int,
    amenities: {
      for (final a in _strings(json['amenities'])) Amenity.values.byName(a),
    },
    host: json['host'] as String,
    policy: CancellationPolicy.values.byName(json['policy'] as String),
    x: (json['x'] as num).toDouble(),
    y: (json['y'] as num).toDouble(),
    openMonth: json['openMonth'] as int,
    closeMonth: json['closeMonth'] as int,
    minNights: json['minNights'] as int,
    houseRules: _strings(json['houseRules']),
    nearby: _strings(json['nearby']),
  ),
  toJson: (s) => {
    'id': s.id,
    'name': s.name,
    'region': s.region,
    'about': s.about,
    'priceCents': s.priceCents,
    'amenities': [for (final a in s.amenities) a.name],
    'host': s.host,
    'policy': s.policy.name,
    'x': s.x,
    'y': s.y,
    'openMonth': s.openMonth,
    'closeMonth': s.closeMonth,
    'minNights': s.minNights,
    'houseRules': s.houseRules,
    'nearby': s.nearby,
  },
);

RestRepository<Occupancy> occupancyRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/occupancy',
  fromJson: (json) => Occupancy(
    id: json['id'] as String,
    siteId: json['siteId'] as String,
    plot: json['plot'] as int,
    dates: _dates(json),
  ),
  toJson: (o) => {
    'id': o.id,
    'siteId': o.siteId,
    'plot': o.plot,
    'checkIn': o.dates.start.toIso8601String(),
    'nights': o.dates.nights,
  },
);

RestRepository<Booking> bookingRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/bookings',
  fromJson: (json) => Booking(
    id: json['id'] as String,
    siteId: json['siteId'] as String,
    siteName: json['siteName'] as String,
    plot: Plot(json['plot'] as int),
    dates: _dates(json),
    guests: json['guests'] as int,
    pets: json['pets'] as int,
    extras: {for (final e in _strings(json['extras'])) Extra.values.byName(e)},
    paidCents: json['paidCents'] as int,
    code: json['code'] as String,
    note: json['note'] as String,
    cancelled: json['cancelled'] as bool,
    refundCents: json['refundCents'] as int,
  ),
  toJson: (b) => {
    'id': b.id,
    'siteId': b.siteId,
    'siteName': b.siteName,
    'plot': b.plot.number,
    'checkIn': b.dates.start.toIso8601String(),
    'nights': b.dates.nights,
    'guests': b.guests,
    'pets': b.pets,
    'extras': [for (final e in b.extras) e.name],
    'paidCents': b.paidCents,
    'code': b.code,
    'note': b.note,
    'cancelled': b.cancelled,
    'refundCents': b.refundCents,
  },
);

RestRepository<SavedSite> savedRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/saved',
  fromJson: (json) => SavedSite(id: json['id'] as String),
  toJson: (s) => {'id': s.id},
);

RestRepository<SiteReview> reviewRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/reviews',
  fromJson: (json) => SiteReview(
    id: json['id'] as String,
    siteId: json['siteId'] as String,
    author: json['author'] as String,
    stars: json['stars'] as int,
    text: json['text'] as String,
    date: DateTime.parse(json['date'] as String),
    bookingId: json['bookingId'] as String,
  ),
  toJson: (r) => {
    'id': r.id,
    'siteId': r.siteId,
    'author': r.author,
    'stars': r.stars,
    'text': r.text,
    'date': r.date.toIso8601String(),
    'bookingId': r.bookingId,
  },
);

RestRepository<GearItem> gearRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/gear',
  fromJson: (json) => GearItem(
    id: json['id'] as String,
    name: json['name'] as String,
    group: json['group'] as String,
    bookingId: json['bookingId'] as String,
    packed: json['packed'] as bool,
  ),
  toJson: (g) => {
    'id': g.id,
    'name': g.name,
    'group': g.group,
    'bookingId': g.bookingId,
    'packed': g.packed,
  },
);

RestRepository<Meal> mealRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/meals',
  fromJson: (json) => Meal(
    id: json['id'] as String,
    bookingId: json['bookingId'] as String,
    day: json['day'] as int,
    slot: MealSlot.values.byName(json['slot'] as String),
    name: json['name'] as String,
    ingredients: _strings(json['ingredients']),
  ),
  toJson: (m) => {
    'id': m.id,
    'bookingId': m.bookingId,
    'day': m.day,
    'slot': m.slot.name,
    'name': m.name,
    'ingredients': m.ingredients,
  },
);

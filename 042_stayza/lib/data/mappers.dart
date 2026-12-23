import 'package:stayza/core/core.dart';

import '../domain/booking.dart';
import '../domain/conversation.dart';
import '../domain/listing.dart';
import '../domain/review.dart';
import '../domain/wishlist.dart';

RestRepository<Listing> listingRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/listings',
  fromJson: (j) => Listing(
    id: j['id'] as String,
    title: j['title'] as String,
    city: j['city'] as String,
    country: j['country'] as String,
    type: j['type'] as String,
    host: j['host'] as String,
    nightly: (j['nightly'] as num).toDouble(),
    cleaningFee: (j['cleaningFee'] as num).toDouble(),
    guests: j['guests'] as int,
    bedrooms: j['bedrooms'] as int,
    beds: j['beds'] as int,
    baths: j['baths'] as int,
    amenities: (j['amenities'] as List<dynamic>).cast<String>(),
    color: j['color'] as int,
    about: j['about'] as String,
    neighbourhood: j['neighbourhood'] as String,
    address: j['address'] as String,
    policy: CancelPolicy.values.byName(j['policy'] as String),
    minNights: j['minNights'] as int,
    checkInHour: j['checkInHour'] as int,
    checkOutHour: j['checkOutHour'] as int,
    petsAllowed: j['petsAllowed'] as bool,
    blocked: [
      for (final s in (j['blocked'] as List<dynamic>).cast<Json>())
        DateSpan(
          DateTime.parse(s['from'] as String),
          DateTime.parse(s['to'] as String),
        ),
    ],
  ),
  toJson: (l) => {
    'id': l.id,
    'title': l.title,
    'city': l.city,
    'country': l.country,
    'type': l.type,
    'host': l.host,
    'nightly': l.nightly,
    'cleaningFee': l.cleaningFee,
    'guests': l.guests,
    'bedrooms': l.bedrooms,
    'beds': l.beds,
    'baths': l.baths,
    'amenities': l.amenities,
    'color': l.color,
    'about': l.about,
    'neighbourhood': l.neighbourhood,
    'address': l.address,
    'policy': l.policy.name,
    'minNights': l.minNights,
    'checkInHour': l.checkInHour,
    'checkOutHour': l.checkOutHour,
    'petsAllowed': l.petsAllowed,
    'blocked': [
      for (final s in l.blocked)
        {'from': s.from.toIso8601String(), 'to': s.to.toIso8601String()},
    ],
  },
);

RestRepository<Booking> bookingRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/bookings',
  fromJson: (j) => Booking(
    id: j['id'] as String,
    listingId: j['listingId'] as String,
    checkIn: DateTime.parse(j['checkIn'] as String),
    checkOut: DateTime.parse(j['checkOut'] as String),
    guests: j['guests'] as int,
    infants: j['infants'] as int? ?? 0,
    pets: j['pets'] as int? ?? 0,
    total: (j['total'] as num).toDouble(),
    code: j['code'] as String? ?? '',
    promo: j['promo'] as String? ?? '',
    bookedAt: DateTime.tryParse(j['bookedAt'] as String? ?? ''),
    paidCents: j['paidCents'] as int?,
    refundCents: j['refundCents'] as int?,
  ),
  toJson: (b) => {
    'id': b.id,
    'listingId': b.listingId,
    'checkIn': b.checkIn.toIso8601String(),
    'checkOut': b.checkOut.toIso8601String(),
    'guests': b.guests,
    'infants': b.infants,
    'pets': b.pets,
    'total': b.total,
    'code': b.code,
    'promo': b.promo,
    'bookedAt': b.bookedAt?.toIso8601String(),
    'paidCents': b.paidCents,
    'refundCents': b.refundCents,
  },
);

RestRepository<Review> reviewRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/reviews',
  fromJson: (j) => Review(
    id: j['id'] as String,
    listingId: j['listingId'] as String,
    author: j['author'] as String,
    rating: j['rating'] as int,
    text: j['text'] as String,
    date: DateTime.parse(j['date'] as String),
    bookingId: j['bookingId'] as String?,
    reply: j['reply'] as String? ?? '',
  ),
  toJson: (r) => {
    'id': r.id,
    'listingId': r.listingId,
    'author': r.author,
    'rating': r.rating,
    'text': r.text,
    'date': r.date.toIso8601String(),
    'bookingId': r.bookingId,
    'reply': r.reply,
  },
);

RestRepository<Wishlist> wishlistRepository(ApiClient api) => RestRepository(
  api: api,
  path: '/wishlists',
  fromJson: (j) => Wishlist(
    id: j['id'] as String,
    name: j['name'] as String,
    listingIds: (j['listingIds'] as List<dynamic>).cast<String>(),
  ),
  toJson: (w) => {'id': w.id, 'name': w.name, 'listingIds': w.listingIds},
);

RestRepository<Conversation> conversationRepository(ApiClient api) =>
    RestRepository(
      api: api,
      path: '/conversations',
      fromJson: (j) => Conversation(
        id: j['id'] as String,
        listingId: j['listingId'] as String,
        unread: j['unread'] as int,
        messages: [
          for (final m in (j['messages'] as List<dynamic>).cast<Json>())
            Message(
              id: m['id'] as String,
              text: m['text'] as String,
              at: DateTime.parse(m['at'] as String),
              fromHost: m['fromHost'] as bool,
              isAutomatic: m['isAutomatic'] as bool? ?? false,
            ),
        ],
      ),
      toJson: (c) => {
        'id': c.id,
        'listingId': c.listingId,
        'unread': c.unread,
        'messages': [
          for (final m in c.messages)
            {
              'id': m.id,
              'text': m.text,
              'at': m.at.toIso8601String(),
              'fromHost': m.fromHost,
              'isAutomatic': m.isAutomatic,
            },
        ],
      },
    );

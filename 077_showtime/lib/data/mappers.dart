import 'package:showtime/core/core.dart';

import '../domain/box_office.dart';
import '../domain/payment_card.dart';

DateTime _date(Object? value) => DateTime.parse(value! as String);
int _int(Object? value) => (value! as num).toInt();
Map<String, int> _counts(Object? value) =>
    (value! as Json).map((k, v) => MapEntry(k, _int(v)));

abstract final class MovieMapper {
  static Movie fromJson(Json j) => Movie(
    id: j['id'] as String,
    title: j['title'] as String,
    genre: j['genre'] as String,
    minutes: _int(j['minutes']),
    rating: (j['rating'] as num).toDouble(),
    ratingCount: _int(j['ratingCount']),
    certificate: j['certificate'] as String,
    synopsis: j['synopsis'] as String,
    color: _int(j['color']),
    scene: j['scene'] as String,
    director: j['director'] as String,
    cast: [
      for (final c in (j['cast'] as List<dynamic>).cast<Json>())
        CastMember(c['name'] as String, c['role'] as String),
    ],
    releaseDate: _date(j['releaseDate']),
  );

  static Json toJson(Movie m) => {
    'id': m.id,
    'title': m.title,
    'genre': m.genre,
    'minutes': m.minutes,
    'rating': m.rating,
    'ratingCount': m.ratingCount,
    'certificate': m.certificate,
    'synopsis': m.synopsis,
    'color': m.color,
    'scene': m.scene,
    'director': m.director,
    'cast': [
      for (final c in m.cast) {'name': c.name, 'role': c.role},
    ],
    'releaseDate': m.releaseDate.toIso8601String(),
  };
}

abstract final class CinemaMapper {
  static Cinema fromJson(Json j) => Cinema(
    id: j['id'] as String,
    name: j['name'] as String,
    address: j['address'] as String,
    kilometres: (j['kilometres'] as num).toDouble(),
    color: _int(j['color']),
    amenities: (j['amenities'] as List<dynamic>).cast<String>(),
  );

  static Json toJson(Cinema c) => {
    'id': c.id,
    'name': c.name,
    'address': c.address,
    'kilometres': c.kilometres,
    'color': c.color,
    'amenities': c.amenities,
  };
}

abstract final class ScreeningMapper {
  static Screening fromJson(Json j) => Screening(
    id: j['id'] as String,
    movieId: j['movieId'] as String,
    cinemaId: j['cinemaId'] as String,
    screen: _int(j['screen']),
    format: ScreenFormat.values.byName(j['format'] as String),
    startsAt: _date(j['startsAt']),
  );

  static Json toJson(Screening s) => {
    'id': s.id,
    'movieId': s.movieId,
    'cinemaId': s.cinemaId,
    'screen': s.screen,
    'format': s.format.name,
    'startsAt': s.startsAt.toIso8601String(),
  };
}

abstract final class SnackMapper {
  static Snack fromJson(Json j) => Snack(
    id: j['id'] as String,
    name: j['name'] as String,
    detail: j['detail'] as String,
    category: j['category'] as String,
    cents: _int(j['cents']),
  );

  static Json toJson(Snack s) => {
    'id': s.id,
    'name': s.name,
    'detail': s.detail,
    'category': s.category,
    'cents': s.cents,
  };
}

abstract final class TicketMapper {
  static Ticket fromJson(Json j) => Ticket(
    id: j['id'] as String,
    code: j['code'] as String,
    screeningId: j['screeningId'] as String,
    movieId: j['movieId'] as String,
    cinemaId: j['cinemaId'] as String,
    screen: _int(j['screen']),
    format: j['format'] as String,
    startsAt: _date(j['startsAt']),
    minutes: _int(j['minutes']),
    seats: (j['seats'] as List<dynamic>).cast<String>(),
    fares: _counts(j['fares']),
    snacks: _counts(j['snacks']),
    totalCents: _int(j['totalCents']),
    feeCents: _int(j['feeCents']),
    pointsEarned: _int(j['pointsEarned']),
    pointsSpent: _int(j['pointsSpent']),
    cardLabel: j['cardLabel'] as String,
    bookedAt: _date(j['bookedAt']),
    cancelledAt: j['cancelledAt'] == null ? null : _date(j['cancelledAt']),
    refundCents: _int(j['refundCents'] ?? 0),
  );

  static Json toJson(Ticket t) => {
    'id': t.id,
    'code': t.code,
    'screeningId': t.screeningId,
    'movieId': t.movieId,
    'cinemaId': t.cinemaId,
    'screen': t.screen,
    'format': t.format,
    'startsAt': t.startsAt.toIso8601String(),
    'minutes': t.minutes,
    'seats': t.seats,
    'fares': t.fares,
    'snacks': t.snacks,
    'totalCents': t.totalCents,
    'feeCents': t.feeCents,
    'pointsEarned': t.pointsEarned,
    'pointsSpent': t.pointsSpent,
    'cardLabel': t.cardLabel,
    'bookedAt': t.bookedAt.toIso8601String(),
    'cancelledAt': t.cancelledAt?.toIso8601String(),
    'refundCents': t.refundCents,
  };
}

abstract final class ReviewMapper {
  static Review fromJson(Json j) => Review(
    id: j['id'] as String,
    movieId: j['movieId'] as String,
    author: j['author'] as String,
    stars: _int(j['stars']),
    text: j['text'] as String,
    createdAt: _date(j['createdAt']),
    isMine: j['isMine'] as bool? ?? false,
    hasSpoilers: j['hasSpoilers'] as bool? ?? false,
  );

  static Json toJson(Review r) => {
    'id': r.id,
    'movieId': r.movieId,
    'author': r.author,
    'stars': r.stars,
    'text': r.text,
    'createdAt': r.createdAt.toIso8601String(),
    'isMine': r.isMine,
    'hasSpoilers': r.hasSpoilers,
  };
}

abstract final class WatchItemMapper {
  static WatchItem fromJson(Json j) =>
      WatchItem(id: j['id'] as String, addedAt: _date(j['addedAt']));

  static Json toJson(WatchItem w) => {
    'id': w.id,
    'addedAt': w.addedAt.toIso8601String(),
  };
}

abstract final class RewardMapper {
  static Reward fromJson(Json j) => Reward(
    id: j['id'] as String,
    name: j['name'] as String,
    detail: j['detail'] as String,
    points: _int(j['points']),
    kind: RewardKind.values.byName(j['kind'] as String),
    snackId: j['snackId'] as String?,
  );

  static Json toJson(Reward r) => {
    'id': r.id,
    'name': r.name,
    'detail': r.detail,
    'points': r.points,
    'kind': r.kind.name,
    'snackId': r.snackId,
  };
}

abstract final class PromoMapper {
  static PromoCode fromJson(Json j) => PromoCode(
    id: j['id'] as String,
    detail: j['detail'] as String,
    percent: _int(j['percent']),
    minimumCents: _int(j['minimumCents']),
    expiresAt: _date(j['expiresAt']),
  );

  static Json toJson(PromoCode p) => {
    'id': p.id,
    'detail': p.detail,
    'percent': p.percent,
    'minimumCents': p.minimumCents,
    'expiresAt': p.expiresAt.toIso8601String(),
  };
}

abstract final class CardMapper {
  static PaymentCard fromJson(Json j) => PaymentCard(
    id: j['id'] as String,
    nickname: j['nickname'] as String,
    lastFour: j['lastFour'] as String,
    expiryMonth: _int(j['expiryMonth']),
    expiryYear: _int(j['expiryYear']),
    isDefault: j['isDefault'] as bool? ?? false,
  );

  static Json toJson(PaymentCard c) => {
    'id': c.id,
    'nickname': c.nickname,
    'lastFour': c.lastFour,
    'expiryMonth': c.expiryMonth,
    'expiryYear': c.expiryYear,
    'isDefault': c.isDefault,
  };
}

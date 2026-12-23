import 'package:recordbox/core/core.dart';

import '../domain/crate.dart';

DateTime _date(Object? value) => DateTime.parse(value! as String);
DateTime? _maybeDate(Object? value) => value == null ? null : _date(value);
int _int(Object? value) => (value! as num).toInt();
Grade _grade(Object? value) => Grade.values.byName(value! as String);

abstract final class RecordMapper {
  static VinylRecord fromJson(Json j) => VinylRecord(
    id: j['id'] as String,
    title: j['title'] as String,
    artist: j['artist'] as String,
    label: j['label'] as String,
    catalogue: j['catalogue'] as String,
    genre: j['genre'] as String,
    year: _int(j['year']),
    format: DiscFormat.values.byName(j['format'] as String),
    color: _int(j['color']),
    media: _grade(j['media']),
    sleeve: _grade(j['sleeve']),
    mintCents: _int(j['mintCents']),
    paidCents: _int(j['paidCents']),
    acquiredAt: _date(j['acquiredAt']),
    shelfId: j['shelfId'] as String?,
    tracks: [
      for (final t in (j['tracks'] as List<dynamic>).cast<Json>())
        Track(
          side: t['side'] as String,
          title: t['title'] as String,
          seconds: _int(t['seconds']),
        ),
    ],
    notes: j['notes'] as String? ?? '',
    cleanedAt: _maybeDate(j['cleanedAt']),
  );

  static Json toJson(VinylRecord r) => {
    'id': r.id,
    'title': r.title,
    'artist': r.artist,
    'label': r.label,
    'catalogue': r.catalogue,
    'genre': r.genre,
    'year': r.year,
    'format': r.format.name,
    'color': r.color,
    'media': r.media.name,
    'sleeve': r.sleeve.name,
    'mintCents': r.mintCents,
    'paidCents': r.paidCents,
    'acquiredAt': r.acquiredAt.toIso8601String(),
    'shelfId': r.shelfId,
    'tracks': [
      for (final t in r.tracks)
        {'side': t.side, 'title': t.title, 'seconds': t.seconds},
    ],
    'notes': r.notes,
    'cleanedAt': r.cleanedAt?.toIso8601String(),
  };
}

abstract final class ShelfMapper {
  static Shelf fromJson(Json j) => Shelf(
    id: j['id'] as String,
    name: j['name'] as String,
    capacity: _int(j['capacity']),
  );

  static Json toJson(Shelf s) => {
    'id': s.id,
    'name': s.name,
    'capacity': s.capacity,
  };
}

abstract final class SpinMapper {
  static Spin fromJson(Json j) => Spin(
    id: j['id'] as String,
    recordId: j['recordId'] as String,
    at: _date(j['at']),
    sides: (j['sides'] as List<dynamic>).cast<String>(),
    seconds: _int(j['seconds']),
  );

  static Json toJson(Spin s) => {
    'id': s.id,
    'recordId': s.recordId,
    'at': s.at.toIso8601String(),
    'sides': s.sides,
    'seconds': s.seconds,
  };
}

abstract final class StylusMapper {
  static Stylus fromJson(Json j) => Stylus(
    id: j['id'] as String,
    name: j['name'] as String,
    fittedAt: _date(j['fittedAt']),
    lifeHours: _int(j['lifeHours']),
    priorHours: _int(j['priorHours'] ?? 0),
  );

  static Json toJson(Stylus s) => {
    'id': s.id,
    'name': s.name,
    'fittedAt': s.fittedAt.toIso8601String(),
    'lifeHours': s.lifeHours,
    'priorHours': s.priorHours,
  };
}

abstract final class LoanMapper {
  static Loan fromJson(Json j) => Loan(
    id: j['id'] as String,
    recordId: j['recordId'] as String,
    borrower: j['borrower'] as String,
    lentAt: _date(j['lentAt']),
    dueAt: _date(j['dueAt']),
    returnedAt: _maybeDate(j['returnedAt']),
    note: j['note'] as String? ?? '',
  );

  static Json toJson(Loan l) => {
    'id': l.id,
    'recordId': l.recordId,
    'borrower': l.borrower,
    'lentAt': l.lentAt.toIso8601String(),
    'dueAt': l.dueAt.toIso8601String(),
    'returnedAt': l.returnedAt?.toIso8601String(),
    'note': l.note,
  };
}

abstract final class WantMapper {
  static Want fromJson(Json j) => Want(
    id: j['id'] as String,
    title: j['title'] as String,
    artist: j['artist'] as String,
    genre: j['genre'] as String,
    year: _int(j['year']),
    color: _int(j['color']),
    maxCents: _int(j['maxCents']),
    minimumMedia: _grade(j['minimumMedia']),
    isPriority: j['isPriority'] as bool? ?? false,
    notes: j['notes'] as String? ?? '',
  );

  static Json toJson(Want w) => {
    'id': w.id,
    'title': w.title,
    'artist': w.artist,
    'genre': w.genre,
    'year': w.year,
    'color': w.color,
    'maxCents': w.maxCents,
    'minimumMedia': w.minimumMedia.name,
    'isPriority': w.isPriority,
    'notes': w.notes,
  };
}

abstract final class ListingMapper {
  static Listing fromJson(Json j) => Listing(
    id: j['id'] as String,
    wantId: j['wantId'] as String,
    seller: j['seller'] as String,
    priceCents: _int(j['priceCents']),
    shippingCents: _int(j['shippingCents']),
    media: _grade(j['media']),
    sleeve: _grade(j['sleeve']),
    listedAt: _date(j['listedAt']),
  );

  static Json toJson(Listing l) => {
    'id': l.id,
    'wantId': l.wantId,
    'seller': l.seller,
    'priceCents': l.priceCents,
    'shippingCents': l.shippingCents,
    'media': l.media.name,
    'sleeve': l.sleeve.name,
    'listedAt': l.listedAt.toIso8601String(),
  };
}

abstract final class SaleMapper {
  static Sale fromJson(Json j) => Sale(
    id: j['id'] as String,
    title: j['title'] as String,
    artist: j['artist'] as String,
    color: _int(j['color']),
    genre: j['genre'] as String,
    year: _int(j['year']),
    paidCents: _int(j['paidCents']),
    soldCents: _int(j['soldCents']),
    feesCents: _int(j['feesCents']),
    soldAt: _date(j['soldAt']),
    buyer: j['buyer'] as String? ?? '',
  );

  static Json toJson(Sale s) => {
    'id': s.id,
    'title': s.title,
    'artist': s.artist,
    'color': s.color,
    'genre': s.genre,
    'year': s.year,
    'paidCents': s.paidCents,
    'soldCents': s.soldCents,
    'feesCents': s.feesCents,
    'soldAt': s.soldAt.toIso8601String(),
    'buyer': s.buyer,
  };
}

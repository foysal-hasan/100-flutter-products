import 'package:recordbox/core/core.dart';

import 'record.dart';

/// A record lent to someone.
class Loan extends Entity {
  const Loan({
    required this.id,
    required this.recordId,
    required this.borrower,
    required this.lentAt,
    required this.dueAt,
    this.returnedAt,
    this.note = '',
  });

  @override
  final String id;
  final String recordId;
  final String borrower;
  final DateTime lentAt;

  /// Last day the loan is on time.
  final DateTime dueAt;
  final DateTime? returnedAt;
  final String note;

  bool get isOut => returnedAt == null;

  /// Whole days past the due day; zero or less while on time.
  int daysLate(DateTime now) => DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(dueAt.year, dueAt.month, dueAt.day)).inDays;

  bool isOverdue(DateTime now) => isOut && daysLate(now) > 0;

  Loan copyWith({DateTime? dueAt, DateTime? Function()? returnedAt}) => Loan(
    id: id,
    recordId: recordId,
    borrower: borrower,
    lentAt: lentAt,
    dueAt: dueAt ?? this.dueAt,
    returnedAt: returnedAt == null ? this.returnedAt : returnedAt(),
    note: note,
  );

  @override
  List<Object?> get props => [
    id,
    recordId,
    borrower,
    lentAt,
    dueAt,
    returnedAt,
    note,
  ];
}

/// A record the user is looking for, with the terms they would accept.
class Want extends Entity {
  const Want({
    required this.id,
    required this.title,
    required this.artist,
    required this.genre,
    required this.year,
    required this.color,
    required this.maxCents,
    required this.minimumMedia,
    this.isPriority = false,
    this.notes = '',
  });

  @override
  final String id;
  final String title;
  final String artist;
  final String genre;
  final int year;
  final int color;

  /// Most the user will pay, shipping included.
  final int maxCents;
  final Grade minimumMedia;
  final bool isPriority;
  final String notes;

  @override
  List<Object?> get props => [
    id,
    title,
    artist,
    genre,
    year,
    color,
    maxCents,
    minimumMedia,
    isPriority,
    notes,
  ];
}

/// A copy for sale that belongs to a [Want].
class Listing extends Entity {
  const Listing({
    required this.id,
    required this.wantId,
    required this.seller,
    required this.priceCents,
    required this.shippingCents,
    required this.media,
    required this.sleeve,
    required this.listedAt,
  });

  @override
  final String id;
  final String wantId;
  final String seller;
  final int priceCents;
  final int shippingCents;
  final Grade media;
  final Grade sleeve;
  final DateTime listedAt;

  int get totalCents => priceCents + shippingCents;

  /// Within budget and in good enough shape.
  bool matches(Want want) =>
      totalCents <= want.maxCents && media.isAtLeast(want.minimumMedia);

  @override
  List<Object?> get props => [
    id,
    wantId,
    seller,
    priceCents,
    shippingCents,
    media,
    sleeve,
    listedAt,
  ];
}

/// A finished sale. Keeps its own copy of the record, which leaves the crate.
class Sale extends Entity {
  const Sale({
    required this.id,
    required this.title,
    required this.artist,
    required this.color,
    required this.genre,
    required this.year,
    required this.paidCents,
    required this.soldCents,
    required this.feesCents,
    required this.soldAt,
    this.buyer = '',
  });

  factory Sale.of(
    VinylRecord record, {
    required String id,
    required int soldCents,
    required int feesCents,
    required DateTime soldAt,
    String buyer = '',
  }) => Sale(
    id: id,
    title: record.title,
    artist: record.artist,
    color: record.color,
    genre: record.genre,
    year: record.year,
    paidCents: record.paidCents,
    soldCents: soldCents,
    feesCents: feesCents,
    soldAt: soldAt,
    buyer: buyer,
  );

  @override
  final String id;
  final String title;
  final String artist;
  final int color;
  final String genre;
  final int year;
  final int paidCents;
  final int soldCents;
  final int feesCents;
  final DateTime soldAt;
  final String buyer;

  int get profitCents => soldCents - feesCents - paidCents;

  @override
  List<Object?> get props => [id, title, soldCents, feesCents, soldAt, buyer];
}

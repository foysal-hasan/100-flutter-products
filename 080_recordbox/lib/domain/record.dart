import 'package:recordbox/core/core.dart';

/// Goldmine grades with the share of the mint price each one fetches.
enum Grade {
  mint('M', 'Mint', 1),
  nearMint('NM', 'Near mint', 0.9),
  veryGoodPlus('VG+', 'Very good plus', 0.65),
  veryGood('VG', 'Very good', 0.4),
  goodPlus('G+', 'Good plus', 0.22),
  good('G', 'Good', 0.15),
  poor('P', 'Poor', 0.05);

  const Grade(this.code, this.label, this.factor);

  final String code;
  final String label;
  final double factor;

  /// Whether this grade is as good as [other] or better.
  bool isAtLeast(Grade other) => index <= other.index;
}

enum DiscFormat {
  lp('LP', 33),
  doubleLp('2 x LP', 33),
  twelveInch('12-inch single', 45),
  sevenInch('7-inch single', 45);

  const DiscFormat(this.label, this.rpm);

  final String label;
  final int rpm;
}

class Track extends Equatable {
  const Track({required this.side, required this.title, required this.seconds});

  final String side;
  final String title;
  final int seconds;

  @override
  List<Object?> get props => [side, title, seconds];
}

/// One pressing on the user's shelf.
class VinylRecord extends Entity {
  const VinylRecord({
    required this.id,
    required this.title,
    required this.artist,
    required this.label,
    required this.catalogue,
    required this.genre,
    required this.year,
    required this.format,
    required this.color,
    required this.media,
    required this.sleeve,
    required this.mintCents,
    required this.paidCents,
    required this.acquiredAt,
    this.shelfId,
    this.tracks = const [],
    this.notes = '',
    this.cleanedAt,
  });

  @override
  final String id;
  final String title;
  final String artist;
  final String label;

  /// Catalogue number printed on the spine.
  final String catalogue;
  final String genre;
  final int year;
  final DiscFormat format;
  final int color;
  final Grade media;
  final Grade sleeve;

  /// Market price of a mint copy.
  final int mintCents;
  final int paidCents;
  final DateTime acquiredAt;
  final String? shelfId;
  final List<Track> tracks;
  final String notes;
  final DateTime? cleanedAt;

  /// Estimated value: the disc counts for 70 percent, the sleeve for 30.
  int get valueCents =>
      (mintCents * (media.factor * 0.7 + sleeve.factor * 0.3)).round();

  String get decade => '${year ~/ 10 * 10}s';

  List<String> get sides => {for (final t in tracks) t.side}.toList()..sort();

  List<Track> tracksOn(String side) =>
      tracks.where((t) => t.side == side).toList();

  int secondsOn(String side) =>
      tracksOn(side).fold(0, (sum, t) => sum + t.seconds);

  VinylRecord copyWith({String? Function()? shelfId, DateTime? cleanedAt}) =>
      VinylRecord(
        id: id,
        title: title,
        artist: artist,
        label: label,
        catalogue: catalogue,
        genre: genre,
        year: year,
        format: format,
        color: color,
        media: media,
        sleeve: sleeve,
        mintCents: mintCents,
        paidCents: paidCents,
        acquiredAt: acquiredAt,
        shelfId: shelfId == null ? this.shelfId : shelfId(),
        tracks: tracks,
        notes: notes,
        cleanedAt: cleanedAt ?? this.cleanedAt,
      );

  @override
  List<Object?> get props => [
    id,
    title,
    artist,
    label,
    catalogue,
    genre,
    year,
    format,
    color,
    media,
    sleeve,
    mintCents,
    paidCents,
    acquiredAt,
    shelfId,
    tracks,
    notes,
    cleanedAt,
  ];
}

class Shelf extends Entity {
  const Shelf({required this.id, required this.name, required this.capacity});

  @override
  final String id;
  final String name;
  final int capacity;

  @override
  List<Object?> get props => [id, name, capacity];
}

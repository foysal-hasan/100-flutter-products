import 'package:showtime/core/core.dart';

class CastMember extends Equatable {
  const CastMember(this.name, this.role);

  final String name;
  final String role;

  @override
  List<Object?> get props => [name, role];
}

class Movie extends Entity {
  const Movie({
    required this.id,
    required this.title,
    required this.genre,
    required this.minutes,
    required this.rating,
    required this.ratingCount,
    required this.certificate,
    required this.synopsis,
    required this.color,
    required this.scene,
    required this.director,
    required this.cast,
    required this.releaseDate,
  });

  @override
  final String id;
  final String title;
  final String genre;
  final int minutes;

  /// Average of [ratingCount] audience ratings, without the user's own.
  final double rating;
  final int ratingCount;
  final String certificate;
  final String synopsis;
  final int color;

  /// Poster illustration.
  final String scene;
  final String director;
  final List<CastMember> cast;
  final DateTime releaseDate;

  String get runtime => '${minutes ~/ 60}h ${minutes % 60}m';

  bool isReleased(DateTime now) => !releaseDate.isAfter(now);

  /// Films rated R admit adults only.
  bool get isAdultsOnly => certificate == 'R';

  @override
  List<Object?> get props => [id, title, rating, ratingCount, releaseDate];
}

enum ScreenFormat {
  standard('Standard', 0, 8, 10),
  threeD('3D', 250, 8, 10),
  recliner('Recliner', 350, 6, 8),
  xl('Giant XL', 450, 9, 10);

  const ScreenFormat(this.label, this.surchargeCents, this.rows, this.columns);

  final String label;
  final int surchargeCents;
  final int rows;
  final int columns;
}

class Cinema extends Entity {
  const Cinema({
    required this.id,
    required this.name,
    required this.address,
    required this.kilometres,
    required this.color,
    required this.amenities,
  });

  @override
  final String id;
  final String name;
  final String address;
  final double kilometres;
  final int color;
  final List<String> amenities;

  @override
  List<Object?> get props => [id, name, address, kilometres, amenities];
}

class Screening extends Entity {
  const Screening({
    required this.id,
    required this.movieId,
    required this.cinemaId,
    required this.screen,
    required this.format,
    required this.startsAt,
  });

  @override
  final String id;
  final String movieId;
  final String cinemaId;
  final int screen;
  final ScreenFormat format;
  final DateTime startsAt;

  /// Online sales close when the film starts.
  bool isOnSale(DateTime now) => startsAt.isAfter(now);

  @override
  List<Object?> get props => [id, movieId, cinemaId, screen, format, startsAt];
}

class Snack extends Entity {
  const Snack({
    required this.id,
    required this.name,
    required this.detail,
    required this.category,
    required this.cents,
  });

  @override
  final String id;
  final String name;
  final String detail;
  final String category;
  final int cents;

  @override
  List<Object?> get props => [id, name, detail, category, cents];
}

import 'package:cinelog/core/core.dart';

enum Venue {
  home('At home'),
  cinema('Cinema'),
  travelling('On the move');

  const Venue(this.label);

  final String label;
}

/// `4` or `4.5`.
String starsLabel(double stars) =>
    stars % 1 == 0 ? '${stars.toInt()}' : '$stars';

/// One diary entry. A film can be watched and rated many times.
class Viewing extends Entity {
  const Viewing({
    required this.id,
    required this.filmId,
    required this.on,
    required this.stars,
    this.review = '',
    this.hasSpoilers = false,
    this.venue = Venue.home,
    this.companions = '',
    this.tags = const [],
  });

  static const maxReview = 600;

  @override
  final String id;
  final String filmId;
  final DateTime on;

  /// 0.5 to 5 in half steps.
  final double stars;
  final String review;
  final bool hasSpoilers;
  final Venue venue;
  final String companions;
  final List<String> tags;

  /// Snaps to the nearest half star within the allowed range.
  static double snap(double stars) => (stars * 2).round().clamp(1, 10) / 2;

  /// Splits `cosy, Rain ,cosy` into at most five distinct lowercase tags.
  static List<String> parseTags(String text) => {
    for (final tag in text.split(','))
      if (tag.trim().isNotEmpty) tag.trim().toLowerCase(),
  }.take(5).toList();

  @override
  List<Object?> get props => [
    id,
    filmId,
    on,
    stars,
    review,
    hasSpoilers,
    venue,
    companions,
    tags,
  ];
}

/// All viewings, with the questions pages ask about them.
class Diary {
  Diary(List<Viewing> viewings)
    : entries = [...viewings]..sort((a, b) => b.on.compareTo(a.on));

  /// Newest first.
  final List<Viewing> entries;

  bool hasSeen(String filmId) => entries.any((v) => v.filmId == filmId);

  List<Viewing> of(String filmId) =>
      entries.where((v) => v.filmId == filmId).toList();

  /// The most recent rating of a film, or null when unseen.
  double? starsFor(String filmId) => of(filmId).firstOrNull?.stars;

  /// Whether the film was already seen before this entry.
  bool isRewatch(Viewing viewing) => of(viewing.filmId).last != viewing;

  List<Viewing> on(DateTime day) =>
      entries.where((v) => v.on.isSameDay(day)).toList();

  List<Viewing> inYear(int year) =>
      entries.where((v) => v.on.year == year).toList();

  /// Years with entries, newest first.
  List<int> get years => {for (final v in entries) v.on.year}.toList();
}

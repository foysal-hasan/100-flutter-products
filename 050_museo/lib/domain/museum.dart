import 'package:museo/core/core.dart';

enum ShowStatus { upcoming, open, closingSoon, closed }

class Exhibition extends Entity {
  const Exhibition({
    required this.id,
    required this.title,
    required this.intro,
    required this.essay,
    required this.curator,
    required this.roomId,
    required this.opens,
    required this.closes,
    this.ticketed = false,
  });

  @override
  final String id;
  final String title;
  final String intro;
  final String essay;
  final String curator;
  final String roomId;
  final DateTime opens;

  /// Last day on view.
  final DateTime closes;

  /// Needs a surcharge on top of general admission.
  final bool ticketed;

  int daysLeft(DateTime now) =>
      (closes.dateOnly.difference(now.dateOnly).inHours / 24).round().clamp(
        0,
        9999,
      );

  ShowStatus status(DateTime now) {
    if (now.dateOnly.isBefore(opens.dateOnly)) return ShowStatus.upcoming;
    if (now.dateOnly.isAfter(closes.dateOnly)) return ShowStatus.closed;
    return daysLeft(now) <= 21 ? ShowStatus.closingSoon : ShowStatus.open;
  }

  bool isOnView(DateTime day) =>
      !day.dateOnly.isBefore(opens.dateOnly) &&
      !day.dateOnly.isAfter(closes.dateOnly);

  @override
  List<Object?> get props => [
    id,
    title,
    intro,
    essay,
    curator,
    roomId,
    opens,
    closes,
    ticketed,
  ];
}

/// Drives the generated picture of a work.
enum ArtStyle {
  landscape,
  seascape,
  figure,
  interior,
  geometry,
  textile,
  sculpture,
  stillLife,
}

enum Medium {
  painting('Painting'),
  sculpture('Sculpture'),
  textile('Textile'),
  paper('Works on paper'),
  photo('Photography');

  const Medium(this.label);

  final String label;
}

class Artist extends Entity {
  const Artist({
    required this.id,
    required this.name,
    required this.born,
    required this.place,
    required this.bio,
    this.died,
  });

  @override
  final String id;
  final String name;
  final int born;
  final int? died;
  final String place;
  final String bio;

  String get years => died == null ? 'born $born' : '$born to $died';

  @override
  List<Object?> get props => [id, name, born, died, place, bio];
}

class Artwork extends Entity {
  const Artwork({
    required this.id,
    required this.stop,
    required this.exhibitionId,
    required this.roomId,
    required this.title,
    required this.artistId,
    required this.artist,
    required this.year,
    required this.medium,
    required this.material,
    required this.size,
    required this.story,
    required this.style,
    required this.color,
    required this.audioSeconds,
  });

  @override
  final String id;

  /// Number on the wall label, typed into the audio guide.
  final int stop;
  final String exhibitionId;
  final String roomId;
  final String title;
  final String artistId;
  final String artist;
  final int year;
  final Medium medium;
  final String material;
  final String size;
  final String story;
  final ArtStyle style;

  /// ARGB value of the leading colour.
  final int color;
  final int audioSeconds;

  bool matches(String query) => '$title $artist $material $year'
      .toLowerCase()
      .contains(query.trim().toLowerCase());

  @override
  List<Object?> get props => [
    id,
    stop,
    exhibitionId,
    roomId,
    title,
    artistId,
    artist,
    year,
    medium,
    material,
    size,
    story,
    style,
    color,
    audioSeconds,
  ];
}

enum Era {
  any('Any time', 0, 9999),
  early('Before 1920', 0, 1919),
  modern('1920 to 1969', 1920, 1969),
  recent('1970 to now', 1970, 9999);

  const Era(this.label, this.from, this.to);

  final String label;
  final int from;
  final int to;
}

enum WorkSort {
  stop('Room order'),
  oldest('Oldest'),
  newest('Newest'),
  artist('Artist');

  const WorkSort(this.label);

  final String label;
}

List<Artwork> filterWorks(
  Iterable<Artwork> works, {
  String query = '',
  Medium? medium,
  Era era = Era.any,
  WorkSort sort = WorkSort.stop,
}) =>
    works
        .where(
          (a) =>
              a.matches(query) &&
              (medium == null || a.medium == medium) &&
              a.year >= era.from &&
              a.year <= era.to,
        )
        .toList()
      ..sort(
        (a, b) => switch (sort) {
          WorkSort.stop => a.stop.compareTo(b.stop),
          WorkSort.oldest => a.year.compareTo(b.year),
          WorkSort.newest => b.year.compareTo(a.year),
          WorkSort.artist => a.artist.compareTo(b.artist),
        },
      );

/// One sentence of a narration with its start and end in seconds.
class Cue extends Equatable {
  const Cue(this.text, this.start, this.end);

  final String text;
  final double start;
  final double end;

  @override
  List<Object?> get props => [text, start, end];
}

/// Splits [story] into sentences timed by their length over [seconds].
List<Cue> transcriptCues(String story, int seconds) {
  final sentences = RegExp(r'[^.!?]+[.!?]*')
      .allMatches(story)
      .map((m) => m.group(0)!.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final total = sentences.fold(0, (sum, s) => sum + s.length);
  var at = 0.0;
  return [
    for (final s in sentences)
      () {
        final start = at;
        at += seconds * s.length / total;
        return Cue(s, start, at);
      }(),
  ];
}

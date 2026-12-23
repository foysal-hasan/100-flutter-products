import 'package:calmspace/core/core.dart';

/// Feelings a session can meet.
enum Mood {
  anxious('Anxious'),
  tired('Tired'),
  scattered('Scattered'),
  low('Low'),
  content('Content');

  const Mood(this.label);

  final String label;
}

enum Topic {
  basics('Basics'),
  stress('Stress'),
  sleep('Sleep'),
  focus('Focus'),
  kindness('Kindness');

  const Topic(this.label);

  final String label;
}

class Meditation extends Entity {
  const Meditation({
    required this.id,
    required this.title,
    required this.guide,
    required this.minutes,
    required this.moods,
    required this.color,
    required this.steps,
    this.topic = Topic.basics,
    this.summary = '',
    this.isFavorite = false,
  });

  @override
  final String id;
  final String title;

  /// Name of the [Guide].
  final String guide;
  final int minutes;
  final List<Mood> moods;
  final int color;

  /// Prompts shown at even intervals through the session.
  final List<String> steps;
  final Topic topic;
  final String summary;
  final bool isFavorite;

  Meditation copyWith({bool? isFavorite}) => Meditation(
    id: id,
    title: title,
    guide: guide,
    minutes: minutes,
    moods: moods,
    color: color,
    steps: steps,
    topic: topic,
    summary: summary,
    isFavorite: isFavorite ?? this.isFavorite,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    guide,
    minutes,
    moods,
    color,
    steps,
    topic,
    summary,
    isFavorite,
  ];
}

/// The step to show at [progress], from 0 to 1.
int stepAt(double progress, int count) =>
    count == 0 ? 0 : (progress * count).floor().clamp(0, count - 1);

class Guide extends Entity {
  const Guide({
    required this.id,
    required this.name,
    required this.style,
    required this.bio,
    required this.color,
  });

  @override
  final String id;
  final String name;
  final String style;
  final String bio;
  final int color;

  @override
  List<Object?> get props => [id, name, style, bio, color];
}

enum LengthFilter {
  any('Any length', 0, 999),
  short('Up to 5 min', 0, 5),
  medium('6 to 10 min', 6, 10),
  long('Over 10 min', 11, 999);

  const LengthFilter(this.label, this.min, this.max);

  final String label;
  final int min;
  final int max;
}

enum SessionSort {
  suggested('Suggested'),
  shortest('Shortest first'),
  longest('Longest first'),
  title('Title');

  const SessionSort(this.label);

  final String label;
}

class SessionFilter extends Equatable {
  const SessionFilter({
    this.query = '',
    this.topic,
    this.length = LengthFilter.any,
    this.favorites = false,
    this.sort = SessionSort.suggested,
  });

  final String query;
  final Topic? topic;
  final LengthFilter length;
  final bool favorites;
  final SessionSort sort;

  bool get isActive =>
      query.trim().isNotEmpty ||
      topic != null ||
      length != LengthFilter.any ||
      favorites;

  SessionFilter copyWith({
    String? query,
    Topic? Function()? topic,
    LengthFilter? length,
    bool? favorites,
    SessionSort? sort,
  }) => SessionFilter(
    query: query ?? this.query,
    topic: topic == null ? this.topic : topic(),
    length: length ?? this.length,
    favorites: favorites ?? this.favorites,
    sort: sort ?? this.sort,
  );

  List<Meditation> apply(List<Meditation> all) {
    final words = query.toLowerCase().split(' ').where((w) => w.isNotEmpty);
    final found = [
      for (final m in all)
        if ((topic == null || m.topic == topic) &&
            m.minutes >= length.min &&
            m.minutes <= length.max &&
            (!favorites || m.isFavorite) &&
            words.every(
              '${m.title} ${m.guide} ${m.topic.label} ${m.summary}'
                  .toLowerCase()
                  .contains,
            ))
          m,
    ];
    switch (sort) {
      case SessionSort.suggested:
        break;
      case SessionSort.shortest:
        found.sort((a, b) => a.minutes.compareTo(b.minutes));
      case SessionSort.longest:
        found.sort((a, b) => b.minutes.compareTo(a.minutes));
      case SessionSort.title:
        found.sort((a, b) => a.title.compareTo(b.title));
    }
    return found;
  }

  @override
  List<Object?> get props => [query, topic, length, favorites, sort];
}

import 'package:podwave/core/core.dart';

class Show extends Entity {
  const Show({
    required this.id,
    required this.title,
    required this.host,
    required this.topic,
    required this.about,
    required this.colorValue,
    required this.isSubscribed,
    this.motif = '',
    this.schedule = '',
    this.followers = 0,
  });

  @override
  final String id;
  final String title;
  final String host;
  final String topic;
  final String about;
  final int colorValue;
  final bool isSubscribed;

  /// Names the cover illustration.
  final String motif;
  final String schedule;
  final int followers;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return [title, host, topic].any((s) => s.toLowerCase().contains(q));
  }

  Show copyWith({bool? isSubscribed}) => Show(
    id: id,
    title: title,
    host: host,
    topic: topic,
    about: about,
    colorValue: colorValue,
    isSubscribed: isSubscribed ?? this.isSubscribed,
    motif: motif,
    schedule: schedule,
    followers: followers,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    host,
    topic,
    about,
    colorValue,
    isSubscribed,
    motif,
    schedule,
    followers,
  ];
}

class Chapter extends Equatable {
  const Chapter(this.title, this.start);

  final String title;
  final Duration start;

  @override
  List<Object?> get props => [title, start];
}

class Episode extends Entity {
  const Episode({
    required this.id,
    required this.showId,
    required this.title,
    required this.notes,
    required this.duration,
    required this.publishedAt,
    this.number = 0,
    this.chapters = const [],
  });

  @override
  final String id;
  final String showId;
  final String title;
  final String notes;
  final Duration duration;
  final DateTime publishedAt;
  final int number;

  /// Ordered by start time.
  final List<Chapter> chapters;

  /// Download size at roughly 128 kbit/s.
  double get megabytes => duration.inSeconds * 0.016;

  /// Index of the chapter playing at [position], or -1 without chapters.
  int chapterAt(Duration position) =>
      chapters.lastIndexWhere((c) => c.start <= position);

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return [
      title,
      notes,
      for (final c in chapters) c.title,
    ].any((s) => s.toLowerCase().contains(q));
  }

  @override
  List<Object?> get props => [
    id,
    showId,
    title,
    notes,
    duration,
    publishedAt,
    number,
    chapters,
  ];
}

/// Playback choices for one show, overriding the app defaults.
class ShowSettings extends Entity {
  const ShowSettings({
    required this.id,
    this.speed,
    this.introSkip = 0,
    this.outroSkip = 0,
    this.autoQueue = false,
  });

  /// The show's id.
  @override
  final String id;

  /// Null uses the default speed.
  final double? speed;

  /// Seconds.
  final int introSkip;
  final int outroSkip;

  /// Adds new episodes to the queue on launch.
  final bool autoQueue;

  bool get isDefault =>
      speed == null && introSkip == 0 && outroSkip == 0 && !autoQueue;

  ShowSettings copyWith({
    double? Function()? speed,
    int? introSkip,
    int? outroSkip,
    bool? autoQueue,
  }) => ShowSettings(
    id: id,
    speed: speed == null ? this.speed : speed(),
    introSkip: introSkip ?? this.introSkip,
    outroSkip: outroSkip ?? this.outroSkip,
    autoQueue: autoQueue ?? this.autoQueue,
  );

  @override
  List<Object?> get props => [id, speed, introSkip, outroSkip, autoQueue];
}

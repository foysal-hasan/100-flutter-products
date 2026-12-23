import 'package:moodlight/core/core.dart';

/// Moods from lowest to highest.
enum Mood {
  awful('Awful'),
  low('Low'),
  okay('Okay'),
  good('Good'),
  great('Great');

  const Mood(this.label);

  final String label;

  int get score => index + 1;

  /// Closest mood to an average score from 1 to 5.
  static Mood ofScore(double score) =>
      values[(score.round() - 1).clamp(0, values.length - 1)];
}

/// Words offered for each mood; neighbours overlap on purpose.
const emotionsByMood = {
  Mood.awful: ['Hopeless', 'Angry', 'Overwhelmed', 'Lonely', 'Numb', 'Afraid'],
  Mood.low: ['Sad', 'Anxious', 'Tired', 'Irritated', 'Lonely', 'Bored'],
  Mood.okay: ['Calm', 'Tired', 'Distracted', 'Bored', 'Content', 'Restless'],
  Mood.good: ['Grateful', 'Calm', 'Hopeful', 'Content', 'Focused', 'Relieved'],
  Mood.great: ['Joyful', 'Proud', 'Excited', 'Loved', 'Grateful', 'Inspired'],
};

/// One check-in. A day can have several.
class MoodEntry extends Entity {
  const MoodEntry({
    required this.id,
    required this.at,
    required this.mood,
    this.activities = const [],
    this.emotions = const [],
    this.note = '',
    this.energy,
    this.sleepHours,
    this.isFavorite = false,
  });

  @override
  final String id;
  final DateTime at;
  final Mood mood;

  /// Ids of the activities ticked.
  final List<String> activities;
  final List<String> emotions;
  final String note;

  /// From 1 (empty) to 5 (full).
  final int? energy;

  /// Sleep in the night before, in half hours.
  final double? sleepHours;
  final bool isFavorite;

  DateTime get day => at.dateOnly;

  MoodEntry withFavorite({required bool isFavorite}) => MoodEntry(
    id: id,
    at: at,
    mood: mood,
    activities: activities,
    emotions: emotions,
    note: note,
    energy: energy,
    sleepHours: sleepHours,
    isFavorite: isFavorite,
  );

  @override
  List<Object?> get props => [
    id,
    at,
    mood,
    activities,
    emotions,
    note,
    energy,
    sleepHours,
    isFavorite,
  ];
}

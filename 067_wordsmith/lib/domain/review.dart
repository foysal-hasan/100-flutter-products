import 'dart:math';

import 'package:wordsmith/core/core.dart';

import 'word.dart';

/// How well a word was recalled.
enum Rating {
  again('Again'),
  hard('Hard'),
  good('Good'),
  easy('Easy');

  const Rating(this.label);
  final String label;
}

enum Strength {
  fresh('New'),
  learning('Learning'),
  familiar('Familiar'),
  mastered('Mastered');

  const Strength(this.label);
  final String label;
}

/// Spaced-repetition state of one word; [id] is the word id.
class Review extends Entity {
  const Review({
    required this.id,
    required this.due,
    required this.firstSeen,
    this.intervalDays = 0,
    this.ease = 2.5,
    this.streak = 0,
    this.lapses = 0,
  });

  @override
  final String id;
  final DateTime due;
  final DateTime firstSeen;
  final int intervalDays;

  /// Interval growth factor, never below [minimumEase].
  final double ease;

  /// Successful recalls in a row.
  final int streak;

  /// Times the word was forgotten after being learned.
  final int lapses;

  static const minimumEase = 1.3;

  bool isDue(DateTime now) => !due.dateOnly.isAfter(now.dateOnly);

  Strength get strength => switch (intervalDays) {
    >= 21 => Strength.mastered,
    >= 7 => Strength.familiar,
    _ => Strength.learning,
  };

  @override
  List<Object?> get props => [
    id,
    due,
    firstSeen,
    intervalDays,
    ease,
    streak,
    lapses,
  ];
}

/// Days until the next review. Better ratings always wait at least as long.
int nextInterval(Review? review, Rating rating) {
  final days = review?.intervalDays ?? 0;
  final ease = review?.ease ?? 2.5;
  if (rating == Rating.again) return 0;
  if (days == 0) {
    return switch (rating) {
      Rating.hard => 1,
      Rating.good => 2,
      _ => 4,
    };
  }
  final hard = max(days + 1, (days * 1.2).round());
  final good = max(hard + 1, (days * ease).round());
  return switch (rating) {
    Rating.hard => hard,
    Rating.good => good,
    _ => max(good + 1, (days * ease * 1.3).round()),
  };
}

/// State of [wordId] after rating it at [now].
Review schedule(Review? review, String wordId, Rating rating, DateTime now) {
  final days = nextInterval(review, rating);
  final forgot = rating == Rating.again;
  return Review(
    id: wordId,
    due: DateTime(now.year, now.month, now.day + days),
    firstSeen: review?.firstSeen ?? now,
    intervalDays: days,
    ease: max(
      Review.minimumEase,
      (review?.ease ?? 2.5) +
          switch (rating) {
            Rating.again => -0.2,
            Rating.hard => -0.15,
            Rating.good => 0,
            Rating.easy => 0.15,
          },
    ),
    streak: forgot ? 0 : (review?.streak ?? 0) + 1,
    lapses: (review?.lapses ?? 0) + (forgot && review != null ? 1 : 0),
  );
}

/// Words to study now: due reviews, longest waiting first, then new words
/// within what is left of [newPerDay].
List<Word> studyQueue(
  List<Word> words,
  Map<String, Review> reviews,
  DateTime now, {
  required int newPerDay,
}) {
  final due = words.where((w) => reviews[w.id]?.isDue(now) ?? false).toList()
    ..sort((a, b) => reviews[a.id]!.due.compareTo(reviews[b.id]!.due));
  final learnedToday = reviews.values
      .where((r) => r.firstSeen.isSameDay(now))
      .length;
  final fresh = words.where((w) => !reviews.containsKey(w.id)).toList()
    ..sort((a, b) {
      final byLevel = a.level.index.compareTo(b.level.index);
      return byLevel == 0 ? a.term.compareTo(b.term) : byLevel;
    });
  return [...due, ...fresh.take(max(0, newPerDay - learnedToday))];
}

/// Reviews falling due on each of the next [days] days. Overdue ones count
/// today.
List<int> forecast(Iterable<Review> reviews, DateTime now, {int days = 7}) => [
  for (var i = 0; i < days; i++)
    reviews.where((r) {
      final day = DateTime(now.year, now.month, now.day + i);
      return i == 0 ? r.isDue(now) : r.due.isSameDay(day);
    }).length,
];

/// `tomorrow`, `6 days`, `3 weeks`, `4 months`
String waitLabel(int days) => switch (days) {
  <= 0 => 'soon',
  1 => '1 day',
  < 21 => '$days days',
  < 60 => '${(days / 7).round()} weeks',
  _ => '${(days / 30).round()} months',
};

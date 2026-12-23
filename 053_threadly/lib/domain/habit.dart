import 'package:threadly/core/core.dart';

import 'note.dart';
import 'timeline.dart';

/// The signed-in user's writing over the last [weeks] weeks.
class Habit extends Equatable {
  const Habit._({
    required this.weeks,
    required this.words,
    required this.streak,
    required this.wordsThisWeek,
    required this.wordsLastWeek,
    required this.best,
  });

  factory Habit.of(Iterable<Note> notes, DateTime now, {int weeks = 6}) {
    final mine = notes.where((n) => n.isMine).toList();
    // UTC days have equal length, so daylight saving cannot shift a cell.
    DateTime day(DateTime d) => DateTime.utc(d.year, d.month, d.day);
    final today = day(now);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final first = monday.subtract(Duration(days: 7 * (weeks - 1)));
    final words = List.filled(weeks * 7, 0);
    final written = <DateTime>{};
    for (final note in mine) {
      final at = day(note.postedAt);
      written.add(at);
      final index = at.difference(first).inDays;
      if (index >= 0 && index < words.length) {
        words[index] += wordCount(note.body);
      }
    }
    // A streak survives until the end of today.
    var cursor = written.contains(today)
        ? today
        : today.subtract(const Duration(days: 1));
    var streak = 0;
    while (written.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int sum(int week) =>
        words.skip(week * 7).take(7).fold<int>(0, (a, b) => a + b);
    return Habit._(
      weeks: weeks,
      words: words,
      streak: streak,
      wordsThisWeek: sum(weeks - 1),
      wordsLastWeek: weeks < 2 ? 0 : sum(weeks - 2),
      best: [...mine]
        ..sort(
          (a, b) =>
              (b.likes + b.reposts * 2).compareTo(a.likes + a.reposts * 2),
        ),
    );
  }

  final int weeks;

  /// Words per day, Monday first, ending with the current week.
  final List<int> words;
  final int streak;
  final int wordsThisWeek;
  final int wordsLastWeek;

  /// Best received first.
  final List<Note> best;

  @override
  List<Object?> get props => [
    weeks,
    words,
    streak,
    wordsThisWeek,
    wordsLastWeek,
    best,
  ];
}

import 'package:pageturner/core/core.dart';

/// Reading on one calendar day. The id is the day itself.
class ReadingDay extends Entity {
  const ReadingDay({
    required this.date,
    required this.seconds,
    required this.words,
  });

  final DateTime date;
  final int seconds;
  final int words;

  static String idFor(DateTime date) => Fmt.pattern('yyyy-MM-dd', date);

  @override
  String get id => idFor(date);

  double get minutes => seconds / 60;

  ReadingDay plus(PageCredit credit) => ReadingDay(
    date: date,
    seconds: seconds + credit.seconds,
    words: words + credit.words,
  );

  @override
  List<Object?> get props => [date, seconds, words];
}

/// Time and words that count for one page view.
class PageCredit extends Equatable {
  const PageCredit(this.seconds, this.words);

  /// Pages left open are credited at no slower than 60 words a minute, so a
  /// phone on the table earns nothing extra. Pages flipped faster than 900
  /// words a minute were not read and earn nothing at all.
  factory PageCredit.of(Duration shown, int words) {
    final minutes = shown.inMilliseconds / 60000;
    if (words == 0 || minutes < words / 900) return none;
    final longest = words / 60;
    return PageCredit(
      ((minutes < longest ? minutes : longest) * 60).round(),
      words,
    );
  }

  static const none = PageCredit(0, 0);

  final int seconds;
  final int words;

  @override
  List<Object?> get props => [seconds, words];
}

double minutesOn(List<ReadingDay> days, DateTime date) => days
    .where((d) => d.date.isSameDay(date))
    .fold(0, (sum, d) => sum + d.minutes);

DateTime _before(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day - days);

/// The [count] days ending with [today], oldest first.
List<DateTime> lastDays(DateTime today, int count) => [
  for (var i = count - 1; i >= 0; i--) _before(today, i),
];

/// Consecutive days meeting [goal] minutes. An unfinished [today] does not
/// break it.
int readingStreak(List<ReadingDay> days, int goal, DateTime today) {
  if (goal <= 0) return 0;
  var offset = minutesOn(days, today) >= goal ? 0 : 1;
  var streak = 0;
  while (minutesOn(days, _before(today, offset)) >= goal) {
    streak++;
    offset++;
  }
  return streak;
}

/// The longest run of days meeting [goal] minutes.
int longestStreak(List<ReadingDay> days, int goal) {
  if (goal <= 0) return 0;
  final met = [
    for (final d in days)
      if (d.minutes >= goal) d.date.dateOnly,
  ]..sort();
  var longest = 0;
  var run = 0;
  for (final (i, day) in met.indexed) {
    run = i > 0 && _before(day, 1) == met[i - 1] ? run + 1 : 1;
    if (run > longest) longest = run;
  }
  return longest;
}

/// Words per minute over the most recent reading, within human limits. New
/// readers start at 220.
int readingSpeed(List<ReadingDay> days) {
  final recent = ([...days]..sort((a, b) => b.date.compareTo(a.date))).take(14);
  final minutes = recent.fold<double>(0, (sum, d) => sum + d.minutes);
  if (minutes < 5) return 220;
  final words = recent.fold<int>(0, (sum, d) => sum + d.words);
  return (words / minutes).round().clamp(80, 600);
}

/// Whole minutes needed for [words], at least one unless there is nothing left.
int minutesFor(int words, int wordsPerMinute) =>
    words == 0 ? 0 : (words / wordsPerMinute).ceil();

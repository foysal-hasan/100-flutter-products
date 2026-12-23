import 'package:wordsmith/core/core.dart';

/// Answers given on one calendar day; [id] is `yyyy-MM-dd`.
class StudyDay extends Entity {
  const StudyDay({required this.id, this.answers = 0, this.correct = 0});

  @override
  final String id;
  final int answers;
  final int correct;

  static String idOf(DateTime day) => Fmt.pattern('yyyy-MM-dd', day);

  DateTime get date => DateTime.parse(id);

  StudyDay plus({required bool correctly}) => StudyDay(
    id: id,
    answers: answers + 1,
    correct: correct + (correctly ? 1 : 0),
  );

  @override
  List<Object?> get props => [id, answers, correct];
}

/// Days in a row with at least one answer. An unfinished today does not break
/// the streak.
int currentStreak(Iterable<StudyDay> days, DateTime now) {
  final active = {
    for (final d in days)
      if (d.answers > 0) d.id,
  };
  bool on(int back) => active.contains(
    StudyDay.idOf(DateTime(now.year, now.month, now.day - back)),
  );
  var back = on(0) ? 0 : 1;
  var streak = 0;
  while (on(back)) {
    streak++;
    back++;
  }
  return streak;
}

int longestStreak(Iterable<StudyDay> days) {
  final dates = [
    for (final d in days)
      if (d.answers > 0) DateTime.utc(d.date.year, d.date.month, d.date.day),
  ]..sort();
  var best = 0;
  var run = 0;
  for (final (i, d) in dates.indexed) {
    run = i > 0 && d.difference(dates[i - 1]).inDays == 1 ? run + 1 : 1;
    if (run > best) best = run;
  }
  return best;
}

/// Share of correct answers over the last [window] days; null without answers.
double? accuracy(Iterable<StudyDay> days, DateTime now, {int window = 30}) {
  final from = DateTime(now.year, now.month, now.day - window + 1);
  var answers = 0;
  var correct = 0;
  for (final d in days) {
    if (d.date.isBefore(from)) continue;
    answers += d.answers;
    correct += d.correct;
  }
  return answers == 0 ? null : correct / answers;
}

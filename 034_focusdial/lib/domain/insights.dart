import 'package:focusdial/core/core.dart';

import 'focus.dart';

DateTime _back(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day - days);

/// Sessions of the [days] days ending on [now].
List<FocusSession> sessionsWithin(
  Iterable<FocusSession> sessions,
  DateTime now,
  int days,
) {
  final from = _back(now, days - 1);
  final to = _back(now, -1);
  return sessions
      .where((s) => !s.startedAt.isBefore(from) && s.startedAt.isBefore(to))
      .toList();
}

/// Days in a row with at least [goal] minutes. Today counts once reached and
/// does not break the streak before.
int goalStreak(Iterable<FocusSession> sessions, DateTime now, int goal) {
  final minutes = _minutesByDay(sessions);
  bool reached(int daysAgo) => (minutes[_back(now, daysAgo)] ?? 0) >= goal;
  var streak = reached(0) ? 1 : 0;
  for (var i = 1; reached(i); i++) {
    streak++;
  }
  return streak;
}

/// The longest run of days with at least [goal] minutes.
int bestStreak(Iterable<FocusSession> sessions, int goal) {
  final days = [
    for (final MapEntry(:key, :value) in _minutesByDay(sessions).entries)
      if (value >= goal) key,
  ]..sort();
  var best = 0;
  var run = 0;
  for (final (i, day) in days.indexed) {
    run = i > 0 && _back(day, 1) == days[i - 1] ? run + 1 : 1;
    if (run > best) best = run;
  }
  return best;
}

Map<DateTime, int> _minutesByDay(Iterable<FocusSession> sessions) {
  final result = <DateTime, int>{};
  for (final s in sessions) {
    result.update(
      s.startedAt.dateOnly,
      (m) => m + s.minutes,
      ifAbsent: () => s.minutes,
    );
  }
  return result;
}

int busiestDay(Iterable<FocusSession> sessions) =>
    _minutesByDay(sessions).values.fold(0, (a, b) => a > b ? a : b);

/// Minutes by weekday (rows, Monday first) and two-hour slot (columns).
/// Sessions count towards the slot in which they started.
List<List<int>> focusHeatmap(Iterable<FocusSession> sessions) {
  final grid = [for (var d = 0; d < 7; d++) List.filled(12, 0)];
  for (final s in sessions) {
    grid[s.startedAt.weekday - 1][s.startedAt.hour ~/ 2] += s.minutes;
  }
  return grid;
}

/// First hour of the two-hour slot with the most focus. Null without data.
int? bestHour(List<List<int>> heatmap) {
  int? best;
  var most = 0;
  for (var slot = 0; slot < 12; slot++) {
    final total = heatmap.fold(0, (sum, day) => sum + day[slot]);
    if (total > most) {
      most = total;
      best = slot * 2;
    }
  }
  return best;
}

double averageRating(Iterable<FocusSession> sessions) {
  final rated = sessions.where((s) => s.rating > 0).toList();
  if (rated.isEmpty) return 0;
  return rated.fold(0, (sum, s) => sum + s.rating) / rated.length;
}

/// Reasons with their count, most frequent first.
List<(DistractionReason, int)> distractionCounts(
  Iterable<FocusSession> sessions,
) {
  final counts = <DistractionReason, int>{};
  for (final reason in sessions.expand((s) => s.distractions)) {
    counts.update(reason, (n) => n + 1, ifAbsent: () => 1);
  }
  return [for (final e in counts.entries) (e.key, e.value)]
    ..sort((a, b) => b.$2.compareTo(a.$2));
}

/// Actual sessions divided by estimated ones over finished tasks. Above one
/// means tasks take longer than planned. Null without finished tasks.
double? estimateRatio(
  Iterable<FocusTask> tasks,
  Iterable<FocusSession> sessions,
) {
  final done = {
    for (final t in tasks)
      if (t.done) t.id: t.estimate,
  };
  final planned = done.values.fold(0, (a, b) => a + b);
  final actual = sessions
      .where((s) => s.completed && done.containsKey(s.taskId))
      .length;
  return planned == 0 || actual == 0 ? null : actual / planned;
}

/// Monday of the week containing [day].
DateTime startOfWeek(DateTime day) => _back(day, day.weekday - 1);

class Milestone extends Equatable {
  const Milestone(this.title, this.description, this.current, this.target);

  final String title;
  final String description;
  final int current;
  final int target;

  bool get isReached => current >= target;
  double get progress => (current / target).clamp(0, 1);

  @override
  List<Object?> get props => [title, description, current, target];
}

List<Milestone> milestones(Iterable<FocusSession> sessions, int dailyGoal) {
  final total = sessions.fold(0, (sum, s) => sum + s.minutes);
  final clean = sessions
      .where((s) => s.completed && s.distractions.isEmpty)
      .length;
  final streak = bestStreak(sessions, dailyGoal);
  final day = busiestDay(sessions);
  final early = sessions.where((s) => s.startedAt.hour < 9).length;
  return [
    Milestone('First turn', 'Finish one session', sessions.length, 1),
    Milestone('Ten hours', 'Focus for 10 hours in total', total, 600),
    Milestone('Fifty hours', 'Focus for 50 hours in total', total, 3000),
    Milestone('Hundred hours', 'Focus for 100 hours in total', total, 6000),
    Milestone('Five in a row', 'Reach your goal 5 days running', streak, 5),
    Milestone('Two weeks', 'Reach your goal 14 days running', streak, 14),
    Milestone('Big day', 'Focus for 4 hours in one day', day, 240),
    Milestone('Undisturbed', '50 rounds without a distraction', clean, 50),
    Milestone('Early start', '15 sessions before nine', early, 15),
  ];
}

/// Sessions as CSV, newest first. Fields with separators are quoted.
String sessionsCsv(
  Iterable<FocusSession> sessions,
  FocusTask? Function(String id) taskById,
  Project? Function(String id) projectById,
) {
  String field(Object value) {
    final text = '$value';
    return text.contains(RegExp('[",\n]'))
        ? '"${text.replaceAll('"', '""')}"'
        : text;
  }

  final sorted = [...sessions]
    ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  return [
    'started,minutes,completed,project,task,rating,distractions,note',
    for (final s in sorted)
      [
        Fmt.pattern('yyyy-MM-dd HH:mm', s.startedAt),
        s.minutes,
        s.completed ? 'yes' : 'no',
        projectById(taskById(s.taskId ?? '')?.projectId ?? '')?.name ?? '',
        taskById(s.taskId ?? '')?.title ?? '',
        s.rating == 0 ? '' : s.rating,
        s.distractions.length,
        s.note,
      ].map(field).join(','),
  ].join('\n');
}

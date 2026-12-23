import 'dart:math';

import 'package:mathsprint/core/core.dart';

import 'run.dart';
import 'skill.dart';

const dailyCount = 20;

DateTime daysBefore(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day - days);

/// Twenty problems that are the same on every device on [day]. They start
/// easy and get harder.
List<Problem> dailySet(DateTime day) {
  final factory = ProblemFactory(
    Random(day.year * 10000 + day.month * 100 + day.day),
  );
  const skills = [
    Skill.addition,
    Skill.subtraction,
    Skill.multiplication,
    Skill.division,
    Skill.missing,
    Skill.percent,
    Skill.squares,
    Skill.order,
  ];
  return [
    for (var i = 0; i < dailyCount; i++)
      factory.next(skills[i % skills.length], 1 + i ~/ 7),
  ];
}

Run? dailyRunOn(Iterable<Run> runs, DateTime day) => runs
    .where((r) => r.kind == RunKind.daily && r.at.isSameDay(day))
    .firstOrNull;

/// Days in a row with a finished daily set. Today may still be open.
int dailyStreak(Iterable<Run> runs, DateTime now) {
  final days = {
    for (final r in runs)
      if (r.kind == RunKind.daily) r.at.dateOnly,
  };
  var day = now.dateOnly;
  if (!days.contains(day)) day = daysBefore(day, 1);
  var count = 0;
  while (days.contains(day)) {
    count++;
    day = daysBefore(day, 1);
  }
  return count;
}

int runsThisWeek(Iterable<Run> runs, DateTime now) {
  final monday = daysBefore(now, now.weekday - 1);
  return runs.where((r) => !r.at.isBefore(monday)).length;
}

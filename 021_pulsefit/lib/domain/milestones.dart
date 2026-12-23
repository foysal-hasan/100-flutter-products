import 'package:pulsefit/core/core.dart';

import 'coach.dart';
import 'plan.dart';
import 'weekly_stats.dart';
import 'workout.dart';

/// A badge earned from the training log.
class Milestone extends Equatable {
  const Milestone(this.title, this.detail, this.current, this.target);

  final String title;
  final String detail;
  final double current;
  final double target;

  bool get earned => current >= target;
  double get progress => (current / target).clamp(0, 1);

  @override
  List<Object?> get props => [title, detail, current, target];
}

List<Milestone> milestones(List<WorkoutLog> logs, DateTime now, int goal) {
  final count = logs.length.toDouble();
  final volume = logs.fold<double>(0, (s, l) => s + l.volume);
  final streak = goalStreak(logs, now, goal).toDouble();
  final heaviest = logs
      .expand((l) => l.workingSets)
      .fold<double>(0, (m, s) => s.weight > m ? s.weight : m);
  final longest = logs.fold<int>(0, (m, l) => l.minutes > m ? l.minutes : m);
  final variety = {for (final l in logs) ...l.exerciseNames}.length.toDouble();
  final early = logs.where((l) => l.date.hour < 8).length.toDouble();
  return [
    Milestone('First rep', 'Finish your first workout', count, 1),
    Milestone('Regular', 'Finish 25 workouts', count, 25),
    Milestone('Half century', 'Finish 50 workouts', count, 50),
    Milestone('On a roll', 'Reach your weekly goal 4 weeks running', streak, 4),
    Milestone('Triple digits', 'Lift 100 kg in any exercise', heaviest, 100),
    Milestone('Elephant', 'Move 50 tonnes in total', volume / 1000, 50),
    Milestone('Long haul', 'Train for 45 minutes in one go', longest / 1, 45),
    Milestone('All-rounder', 'Log 15 different exercises', variety, 15),
    Milestone('Early bird', 'Finish 5 workouts before 8 am', early, 5),
  ];
}

enum NoticeKind { record, missed, goal, today }

/// An inbox entry derived from the log and the plan.
class Notice extends Equatable {
  const Notice({
    required this.kind,
    required this.date,
    required this.title,
    required this.body,
    this.log,
  });

  final NoticeKind kind;
  final DateTime date;
  final String title;
  final String body;

  /// Workout to open when tapped.
  final WorkoutLog? log;

  @override
  List<Object?> get props => [kind, date, title, body, log];
}

/// Newest first, covering the last 30 days.
List<Notice> buildInbox({
  required List<WorkoutLog> logs,
  required List<PlanDay> plan,
  required int goal,
  required DateTime now,
  required String Function(double kg) format,
  required String Function(String programId) programName,
}) {
  final from = DateTime(now.year, now.month, now.day - 30);
  final sorted = [...logs]..sort((a, b) => a.date.compareTo(b.date));
  final notices = <Notice>[];
  final perWeek = <DateTime, int>{};
  for (final log in sorted) {
    final week = startOfWeek(log.date);
    final count = perWeek[week] = (perWeek[week] ?? 0) + 1;
    if (log.date.isBefore(from)) continue;
    for (final r in recordsIn(log, sorted)) {
      notices.add(
        Notice(
          kind: NoticeKind.record,
          date: log.date,
          title: 'New record: ${r.exercise}',
          body: '${format(r.weight)}, up from ${format(r.previous)}',
          log: log,
        ),
      );
    }
    if (count == goal) {
      notices.add(
        Notice(
          kind: NoticeKind.goal,
          date: log.date,
          title: 'Weekly goal reached',
          body: '$goal workouts done in the week of ${Fmt.dayMonth(week)}',
          log: log,
        ),
      );
    }
  }
  for (final day in planWeek(plan, logs, now)) {
    final name = day.plan == null ? '' : programName(day.plan!.programId);
    if (day.status == DayStatus.missed) {
      notices.add(
        Notice(
          kind: NoticeKind.missed,
          date: DateTime(day.date.year, day.date.month, day.date.day, 21),
          title: 'Missed: $name',
          body: 'Planned for ${Fmt.weekday(day.date)}. Move it or skip it.',
        ),
      );
    } else if (day.status == DayStatus.today) {
      notices.add(
        Notice(
          kind: NoticeKind.today,
          date: day.date,
          title: '$name is on today',
          body: 'Your plan has a session waiting for you.',
        ),
      );
    }
  }
  return notices..sort((a, b) => b.date.compareTo(a.date));
}

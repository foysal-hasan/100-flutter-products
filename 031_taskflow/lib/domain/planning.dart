import 'package:taskflow/core/core.dart';

import 'project.dart';
import 'task.dart';

/// Open tasks first, then by due date (undated last), then by priority.
List<Task> sortTasks(Iterable<Task> tasks) => tasks.toList()
  ..sort((a, b) {
    if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
    final byDate = _compareDue(a, b);
    return byDate != 0 ? byDate : a.priority.index.compareTo(b.priority.index);
  });

int _compareDue(Task a, Task b) {
  if (a.due == null || b.due == null) {
    return a.due == b.due ? 0 : (a.due == null ? 1 : -1);
  }
  final byDay = a.due!.dateOnly.compareTo(b.due!.dateOnly);
  if (byDay != 0 || a.hasTime == b.hasTime && !a.hasTime) return byDay;
  if (a.hasTime != b.hasTime) return a.hasTime ? -1 : 1;
  return a.due!.compareTo(b.due!);
}

List<Task> overdueTasks(List<Task> tasks, DateTime now) =>
    sortTasks(tasks.where((t) => t.isOverdue(now)));

List<Task> tasksOn(List<Task> tasks, DateTime day) =>
    sortTasks(tasks.where((t) => t.isDueOn(day)));

double completionRate(Iterable<Task> tasks) =>
    tasks.isEmpty ? 0 : tasks.where((t) => t.isDone).length / tasks.length;

/// `1h 30m`, `45m`, or `2h`.
String formatMinutes(int minutes) => switch ((minutes ~/ 60, minutes % 60)) {
  (0, final m) => '${m}m',
  (final h, 0) => '${h}h',
  (final h, final m) => '${h}h ${m}m',
};

/// Planned work of a day compared with the daily capacity.
class Workload extends Equatable {
  const Workload({
    required this.planned,
    required this.capacity,
    required this.unestimated,
  });

  /// Counts open tasks due on [day]. Overdue work is added to today, because it
  /// competes for the same hours.
  factory Workload.of(
    List<Task> tasks,
    DateTime day,
    DateTime now,
    int capacity,
  ) {
    final due = tasks.where(
      (t) =>
          !t.isDone &&
          (t.isDueOn(day) ||
              day.isSameDay(now) &&
                  t.due != null &&
                  t.due!.dateOnly.isBefore(now.dateOnly)),
    );
    return Workload(
      planned: due.fold(0, (sum, t) => sum + t.estimate),
      capacity: capacity,
      unestimated: due.where((t) => t.estimate == 0).length,
    );
  }

  final int planned;
  final int capacity;
  final int unestimated;

  double get ratio => capacity == 0 ? 0 : planned / capacity;
  bool get isOverbooked => planned > capacity;
  int get left => capacity - planned;

  @override
  List<Object?> get props => [planned, capacity, unestimated];
}

enum AlertKind { overdue, dueSoon, overbooked, deadline, inbox }

/// An entry of the notification inbox, derived from the user's tasks.
class PlannerAlert extends Equatable {
  const PlannerAlert({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    this.taskId,
    this.projectId,
  });

  final String id;
  final AlertKind kind;
  final String title;
  final String body;
  final String? taskId;
  final String? projectId;

  @override
  List<Object?> get props => [id, kind, title, body, taskId, projectId];
}

List<PlannerAlert> plannerAlerts({
  required List<Task> tasks,
  required List<Project> projects,
  required DateTime now,
  required int capacity,
}) {
  final today = now.dateOnly;
  final alerts = <PlannerAlert>[];
  for (final task in tasks.where((t) => !t.isDone && t.hasTime)) {
    final minutes = task.due!.difference(now).inMinutes;
    if (!task.due!.isBefore(now) && minutes <= 120) {
      alerts.add(
        PlannerAlert(
          id: 'soon-${task.id}-${task.due!.millisecondsSinceEpoch}',
          kind: AlertKind.dueSoon,
          title: task.title,
          body: 'Due at ${Fmt.time(task.due!)}, in ${formatMinutes(minutes)}',
          taskId: task.id,
        ),
      );
    }
  }
  for (final task in overdueTasks(tasks, now)) {
    final days = (today.difference(task.due!.dateOnly).inHours / 24).round();
    alerts.add(
      PlannerAlert(
        id: 'overdue-${task.id}-${Fmt.date(task.due!)}',
        kind: AlertKind.overdue,
        title: task.title,
        body: days == 0
            ? 'Was due today at ${Fmt.time(task.due!)}'
            : 'Overdue by $days ${days == 1 ? 'day' : 'days'}',
        taskId: task.id,
      ),
    );
  }
  for (var i = 0; i < 7; i++) {
    final day = DateTime(now.year, now.month, now.day + i);
    final load = Workload.of(tasks, day, now, capacity);
    if (load.isOverbooked) {
      alerts.add(
        PlannerAlert(
          id: 'load-${Fmt.date(day)}-${load.planned}',
          kind: AlertKind.overbooked,
          title: '${i == 0 ? 'Today' : Fmt.pattern('EEEE', day)} is overbooked',
          body:
              '${formatMinutes(load.planned)} planned, '
              '${formatMinutes(-load.left)} over your limit',
        ),
      );
    }
  }
  for (final project in projects.where((p) => !p.archived)) {
    final deadline = project.deadline;
    if (deadline == null) continue;
    final days = (deadline.dateOnly.difference(today).inHours / 24).round();
    final open = tasks
        .where((t) => t.projectId == project.id && !t.isDone)
        .length;
    if (days <= 7 && open > 0) {
      alerts.add(
        PlannerAlert(
          id: 'deadline-${project.id}-${Fmt.date(deadline)}',
          kind: AlertKind.deadline,
          title: project.name,
          body: days < 0
              ? 'Deadline passed with $open open tasks'
              : 'Deadline ${days == 0 ? 'today' : 'in $days ${days == 1 ? 'day' : 'days'}'}, $open open tasks',
          projectId: project.id,
        ),
      );
    }
  }
  final waiting = tasks.where((t) => t.isInbox && !t.isDone).length;
  if (waiting >= 3) {
    alerts.add(
      PlannerAlert(
        id: 'inbox-${Fmt.date(now)}',
        kind: AlertKind.inbox,
        title: 'Inbox needs sorting',
        body: '$waiting tasks have no project yet',
      ),
    );
  }
  return alerts;
}

import 'package:taskflow/core/core.dart';

import 'recurrence.dart';

enum TaskPriority {
  high('High'),
  medium('Medium'),
  low('Low'),
  none('None');

  const TaskPriority(this.label);

  final String label;
}

class Subtask extends Equatable {
  const Subtask({required this.title, this.done = false});

  final String title;
  final bool done;

  Subtask toggled() => Subtask(title: title, done: !done);

  @override
  List<Object?> get props => [title, done];
}

class TaskComment extends Equatable {
  const TaskComment({
    required this.author,
    required this.body,
    required this.at,
  });

  final String author;
  final String body;
  final DateTime at;

  @override
  List<Object?> get props => [author, body, at];
}

class Label extends Entity {
  const Label({required this.id, required this.name, required this.color});

  @override
  final String id;
  final String name;
  final int color;

  @override
  List<Object?> get props => [id, name, color];
}

class Task extends Entity {
  const Task({
    required this.id,
    required this.title,
    required this.createdAt,
    this.projectId,
    this.section,
    this.due,
    this.hasTime = false,
    this.notes = '',
    this.priority = TaskPriority.none,
    this.estimate = 0,
    this.labelIds = const [],
    this.recurrence,
    this.subtasks = const [],
    this.comments = const [],
    this.completedAt,
  });

  @override
  final String id;
  final String title;
  final DateTime createdAt;

  /// Null while the task waits in the inbox.
  final String? projectId;
  final String? section;
  final DateTime? due;

  /// Whether the time part of [due] is meaningful.
  final bool hasTime;
  final String notes;
  final TaskPriority priority;

  /// Expected minutes of work; zero when unknown.
  final int estimate;
  final List<String> labelIds;
  final Recurrence? recurrence;
  final List<Subtask> subtasks;
  final List<TaskComment> comments;
  final DateTime? completedAt;

  bool get isDone => completedAt != null;
  bool get isInbox => projectId == null;
  int get doneSubtasks => subtasks.where((s) => s.done).length;

  bool isDueOn(DateTime day) => due != null && due!.isSameDay(day);

  bool isOverdue(DateTime now) =>
      !isDone &&
      due != null &&
      (due!.dateOnly.isBefore(now.dateOnly) || hasTime && due!.isBefore(now));

  /// Nullable fields take a closure so that they can be cleared.
  Task copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    String? notes,
    String? Function()? projectId,
    String? Function()? section,
    DateTime? Function()? due,
    bool? hasTime,
    TaskPriority? priority,
    int? estimate,
    List<String>? labelIds,
    Recurrence? Function()? recurrence,
    List<Subtask>? subtasks,
    List<TaskComment>? comments,
    DateTime? Function()? completedAt,
  }) => Task(
    id: id ?? this.id,
    title: title ?? this.title,
    createdAt: createdAt ?? this.createdAt,
    notes: notes ?? this.notes,
    projectId: projectId == null ? this.projectId : projectId(),
    section: section == null ? this.section : section(),
    due: due == null ? this.due : due(),
    hasTime: hasTime ?? this.hasTime,
    priority: priority ?? this.priority,
    estimate: estimate ?? this.estimate,
    labelIds: labelIds ?? this.labelIds,
    recurrence: recurrence == null ? this.recurrence : recurrence(),
    subtasks: subtasks ?? this.subtasks,
    comments: comments ?? this.comments,
    completedAt: completedAt == null ? this.completedAt : completedAt(),
  );

  Task toggleSubtask(int index) => copyWith(
    subtasks: [
      for (final (i, s) in subtasks.indexed) i == index ? s.toggled() : s,
    ],
  );

  Task removeSubtask(int index) => copyWith(
    subtasks: [
      for (final (i, s) in subtasks.indexed)
        if (i != index) s,
    ],
  );

  /// Moves the task to [day], keeping its time. Null clears the date, and with
  /// it the repeat rule, which cannot exist without one.
  Task rescheduled(DateTime? day) => day == null
      ? copyWith(due: () => null, hasTime: false, recurrence: () => null)
      : copyWith(
          due: () => DateTime(
            day.year,
            day.month,
            day.day,
            hasTime ? due!.hour : 0,
            hasTime ? due!.minute : 0,
          ),
        );

  @override
  List<Object?> get props => [
    id,
    title,
    createdAt,
    projectId,
    section,
    due,
    hasTime,
    notes,
    priority,
    estimate,
    labelIds,
    recurrence,
    subtasks,
    comments,
    completedAt,
  ];
}

/// The outcome of finishing a task: the closed record and, for repeating tasks,
/// its next occurrence.
typedef Completion = ({Task done, Task? next});

Completion completeTask(
  Task task,
  DateTime now, {
  required String Function() newId,
}) {
  final rule = task.recurrence;
  final done = task.copyWith(completedAt: () => now, recurrence: () => null);
  if (rule == null || task.due == null) return (done: done, next: null);
  return (
    done: done,
    next: task.copyWith(
      id: newId(),
      createdAt: now,
      due: () => rule.nextAfter(task.due!, now),
      subtasks: [for (final s in task.subtasks) Subtask(title: s.title)],
      comments: const [],
    ),
  );
}

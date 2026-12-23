import 'package:classmate/core/core.dart';

import 'exam.dart';

enum Priority {
  low('Low'),
  medium('Medium'),
  high('High');

  const Priority(this.label);
  final String label;
}

class Assignment extends Entity {
  const Assignment({
    required this.id,
    required this.title,
    required this.courseId,
    required this.due,
    this.notes = '',
    this.priority = Priority.medium,
    this.isDone = false,
    this.steps = const [],
    this.repeatWeeks = 0,
  });

  @override
  final String id;
  final String title;
  final String courseId;
  final DateTime due;
  final String notes;
  final Priority priority;
  final bool isDone;
  final List<Topic> steps;

  /// Creates the next occurrence this many weeks later when completed. Zero
  /// means it does not repeat.
  final int repeatWeeks;

  bool isOverdue(DateTime now) =>
      !isDone && due.dateOnly.isBefore(now.dateOnly);

  double get progress => isDone
      ? 1
      : steps.isEmpty
      ? 0
      : steps.where((s) => s.isDone).length / steps.length;

  Assignment copyWith({
    String? id,
    DateTime? due,
    bool? isDone,
    List<Topic>? steps,
    int? repeatWeeks,
  }) => Assignment(
    id: id ?? this.id,
    title: title,
    courseId: courseId,
    due: due ?? this.due,
    notes: notes,
    priority: priority,
    isDone: isDone ?? this.isDone,
    steps: steps ?? this.steps,
    repeatWeeks: repeatWeeks ?? this.repeatWeeks,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    courseId,
    due,
    notes,
    priority,
    isDone,
    steps,
    repeatWeeks,
  ];
}

/// Next occurrence of a repeating assignment, on the first interval after
/// [now]; null when it does not repeat.
Assignment? nextOccurrence(Assignment a, DateTime now, String newId) {
  if (a.repeatWeeks <= 0) return null;
  var due = a.due;
  do {
    due = DateTime(due.year, due.month, due.day + 7 * a.repeatWeeks);
  } while (due.isBefore(now.dateOnly));
  return a.copyWith(
    id: newId,
    due: due,
    isDone: false,
    steps: [for (final s in a.steps) Topic(s.title)],
  );
}

String dueLabel(DateTime due, DateTime now) {
  final days = dayGap(now, due);
  return switch (days) {
    0 => 'Due today',
    1 => 'Due tomorrow',
    < 0 => '${-days}d overdue',
    _ => 'Due in $days days',
  };
}

enum TaskFilter {
  open('To do'),
  week('Next 7 days'),
  overdue('Overdue'),
  done('Completed');

  const TaskFilter(this.label);
  final String label;

  bool matches(Assignment a, DateTime now) => switch (this) {
    open => !a.isDone,
    week => !a.isDone && dayGap(now, a.due) >= 0 && dayGap(now, a.due) <= 7,
    overdue => a.isOverdue(now),
    done => a.isDone,
  };
}

enum TaskSort {
  due('Due date'),
  priority('Priority'),
  course('Course');

  const TaskSort(this.label);
  final String label;

  int compare(Assignment a, Assignment b) {
    final byDue = a.due.compareTo(b.due);
    final primary = switch (this) {
      due => byDue,
      priority => b.priority.index.compareTo(a.priority.index),
      course => a.courseId.compareTo(b.courseId),
    };
    return primary == 0 ? byDue : primary;
  }
}

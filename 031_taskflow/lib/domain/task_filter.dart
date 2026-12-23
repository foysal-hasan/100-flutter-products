import 'package:taskflow/core/core.dart';

import 'planning.dart';
import 'task.dart';

enum DueWindow {
  any('Any date'),
  overdue('Overdue'),
  today('Today'),
  week('Next 7 days'),
  none('No date');

  const DueWindow(this.label);

  final String label;
}

enum TaskSort {
  due('Due date'),
  priority('Priority'),
  newest('Newest'),
  effort('Longest first'),
  title('A to Z');

  const TaskSort(this.label);

  final String label;
}

/// A search with criteria. Named filters are stored and appear under Browse.
class TaskFilter extends Entity {
  const TaskFilter({
    this.id = '',
    this.name = '',
    this.query = '',
    this.window = DueWindow.any,
    this.priorities = const {},
    this.labelIds = const {},
    this.projectId,
    this.includeDone = false,
    this.sort = TaskSort.due,
  });

  @override
  final String id;
  final String name;
  final String query;
  final DueWindow window;
  final Set<TaskPriority> priorities;

  /// A task matches when it has any of these labels.
  final Set<String> labelIds;
  final String? projectId;
  final bool includeDone;
  final TaskSort sort;

  /// Number of criteria beyond the text query.
  int get criteria => [
    window != DueWindow.any,
    priorities.isNotEmpty,
    labelIds.isNotEmpty,
    projectId != null,
    includeDone,
  ].where((active) => active).length;

  TaskFilter copyWith({
    String? id,
    String? name,
    String? query,
    DueWindow? window,
    Set<TaskPriority>? priorities,
    Set<String>? labelIds,
    String? Function()? projectId,
    bool? includeDone,
    TaskSort? sort,
  }) => TaskFilter(
    id: id ?? this.id,
    name: name ?? this.name,
    query: query ?? this.query,
    window: window ?? this.window,
    priorities: priorities ?? this.priorities,
    labelIds: labelIds ?? this.labelIds,
    projectId: projectId == null ? this.projectId : projectId(),
    includeDone: includeDone ?? this.includeDone,
    sort: sort ?? this.sort,
  );

  bool matches(Task task, DateTime now) {
    if (task.isDone && !includeDone) return false;
    if (priorities.isNotEmpty && !priorities.contains(task.priority)) {
      return false;
    }
    if (labelIds.isNotEmpty && !task.labelIds.any(labelIds.contains)) {
      return false;
    }
    if (projectId != null && task.projectId != projectId) return false;
    final text = query.trim().toLowerCase();
    if (text.isNotEmpty) {
      final haystack = [
        task.title,
        task.notes,
        for (final s in task.subtasks) s.title,
        for (final c in task.comments) c.body,
      ].join('\n').toLowerCase();
      if (!text.split(RegExp(r'\s+')).every(haystack.contains)) return false;
    }
    final due = task.due?.dateOnly;
    return switch (window) {
      DueWindow.any => true,
      DueWindow.none => due == null,
      DueWindow.overdue => task.isOverdue(now),
      DueWindow.today => due == now.dateOnly,
      DueWindow.week =>
        due != null &&
            !due.isBefore(now.dateOnly) &&
            due.isBefore(DateTime(now.year, now.month, now.day + 7)),
    };
  }

  List<Task> apply(List<Task> tasks, DateTime now) {
    final result = sortTasks(tasks.where((t) => matches(t, now)));
    // List.sort is not stable, so ties fall back to the due-date order.
    final order = {for (final (i, t) in result.indexed) t.id: i};
    int by(int comparison, Task a, Task b) =>
        comparison != 0 ? comparison : order[a.id]!.compareTo(order[b.id]!);
    return switch (sort) {
      TaskSort.due => result,
      TaskSort.priority =>
        result..sort(
          (a, b) => by(a.priority.index.compareTo(b.priority.index), a, b),
        ),
      TaskSort.newest =>
        result..sort((a, b) => by(b.createdAt.compareTo(a.createdAt), a, b)),
      TaskSort.effort =>
        result..sort((a, b) => by(b.estimate.compareTo(a.estimate), a, b)),
      TaskSort.title =>
        result..sort(
          (a, b) =>
              by(a.title.toLowerCase().compareTo(b.title.toLowerCase()), a, b),
        ),
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    query,
    window,
    priorities,
    labelIds,
    projectId,
    includeDone,
    sort,
  ];
}

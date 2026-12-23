import 'package:taskflow/core/core.dart';

import 'task.dart';

class Project extends Entity {
  const Project({
    required this.id,
    required this.name,
    required this.color,
    this.goal = '',
    this.sections = const [],
    this.deadline,
    this.archived = false,
  });

  @override
  final String id;
  final String name;
  final int color;
  final String goal;
  final List<String> sections;
  final DateTime? deadline;
  final bool archived;

  Project copyWith({
    String? name,
    int? color,
    String? goal,
    List<String>? sections,
    DateTime? Function()? deadline,
    bool? archived,
  }) => Project(
    id: id,
    name: name ?? this.name,
    color: color ?? this.color,
    goal: goal ?? this.goal,
    sections: sections ?? this.sections,
    deadline: deadline == null ? this.deadline : deadline(),
    archived: archived ?? this.archived,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    color,
    goal,
    sections,
    deadline,
    archived,
  ];
}

class TemplateItem extends Equatable {
  const TemplateItem({
    required this.title,
    required this.dayOffset,
    this.section,
    this.estimate = 0,
    this.priority = TaskPriority.none,
  });

  final String title;

  /// Days after the start date. Null leaves the task without a date.
  final int? dayOffset;
  final String? section;
  final int estimate;
  final TaskPriority priority;

  @override
  List<Object?> get props => [title, dayOffset, section, estimate, priority];
}

/// A reusable plan that turns into a project with dated tasks.
class ProjectTemplate extends Entity {
  const ProjectTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.color,
    required this.items,
  });

  @override
  final String id;
  final String name;
  final String description;
  final int color;
  final List<TemplateItem> items;

  List<String> get sections =>
      {for (final item in items) ?item.section}.toList();

  int get lengthInDays => items.fold(
    0,
    (longest, item) =>
        (item.dayOffset ?? 0) > longest ? item.dayOffset! : longest,
  );

  @override
  List<Object?> get props => [id, name, description, color, items];
}

/// Builds the project and tasks described by [template], starting on [start].
({Project project, List<Task> tasks}) instantiateTemplate(
  ProjectTemplate template, {
  required String name,
  required DateTime start,
  required DateTime now,
  required String Function() newId,
}) {
  DateTime day(int offset) =>
      DateTime(start.year, start.month, start.day + offset);
  final project = Project(
    id: newId(),
    name: name,
    color: template.color,
    goal: template.description,
    sections: template.sections,
    deadline: day(template.lengthInDays),
  );
  return (
    project: project,
    tasks: [
      for (final item in template.items)
        Task(
          id: newId(),
          title: item.title,
          createdAt: now,
          projectId: project.id,
          section: item.section,
          due: item.dayOffset == null ? null : day(item.dayOffset!),
          estimate: item.estimate,
          priority: item.priority,
        ),
    ],
  );
}

/// Turns an existing project into a template. Offsets count from its earliest
/// due date.
ProjectTemplate templateFromProject(
  Project project,
  List<Task> tasks, {
  required String id,
}) {
  final dates = [for (final t in tasks) ?t.due?.dateOnly]..sort();
  return ProjectTemplate(
    id: id,
    name: project.name,
    description: project.goal,
    color: project.color,
    items: [
      for (final t in tasks)
        TemplateItem(
          title: t.title,
          section: t.section,
          estimate: t.estimate,
          priority: t.priority,
          dayOffset: t.due == null
              ? null
              : (t.due!.dateOnly.difference(dates.first).inHours / 24).round(),
        ),
    ],
  );
}

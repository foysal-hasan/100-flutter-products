import 'package:taskflow/core/core.dart';

import '../domain/project.dart';
import '../domain/recurrence.dart';
import '../domain/task.dart';
import '../domain/task_filter.dart';

DateTime? _date(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

List<Json> _list(Object? value) =>
    (value as List<dynamic>? ?? const []).cast<Json>();

List<String> _strings(Object? value) =>
    (value as List<dynamic>? ?? const []).cast<String>();

Project projectFromJson(Json json) => Project(
  id: json['id'] as String,
  name: json['name'] as String,
  color: (json['color'] as num).toInt(),
  goal: json['goal'] as String? ?? '',
  sections: _strings(json['sections']),
  deadline: _date(json['deadline']),
  archived: json['archived'] as bool? ?? false,
);

Json projectToJson(Project project) => {
  'id': project.id,
  'name': project.name,
  'color': project.color,
  'goal': project.goal,
  'sections': project.sections,
  'deadline': project.deadline?.toIso8601String(),
  'archived': project.archived,
};

Label labelFromJson(Json json) => Label(
  id: json['id'] as String,
  name: json['name'] as String,
  color: (json['color'] as num).toInt(),
);

Json labelToJson(Label label) => {
  'id': label.id,
  'name': label.name,
  'color': label.color,
};

Recurrence? _recurrenceFromJson(Json? json) => json == null
    ? null
    : Recurrence(
        RecurrenceUnit.values.byName(json['unit'] as String),
        every: (json['every'] as num).toInt(),
        anchorDay: (json['anchorDay'] as num?)?.toInt(),
      );

Task taskFromJson(Json json) => Task(
  id: json['id'] as String,
  title: json['title'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  notes: json['notes'] as String? ?? '',
  projectId: json['projectId'] as String?,
  section: json['section'] as String?,
  due: _date(json['due']),
  hasTime: json['hasTime'] as bool? ?? false,
  priority: TaskPriority.values.byName(json['priority'] as String),
  estimate: (json['estimate'] as num? ?? 0).toInt(),
  labelIds: _strings(json['labelIds']),
  recurrence: _recurrenceFromJson(json['recurrence'] as Json?),
  subtasks: [
    for (final s in _list(json['subtasks']))
      Subtask(title: s['title'] as String, done: s['done'] as bool),
  ],
  comments: [
    for (final c in _list(json['comments']))
      TaskComment(
        author: c['author'] as String,
        body: c['body'] as String,
        at: DateTime.parse(c['at'] as String),
      ),
  ],
  completedAt: _date(json['completedAt']),
);

Json taskToJson(Task task) => {
  'id': task.id,
  'title': task.title,
  'createdAt': task.createdAt.toIso8601String(),
  'notes': task.notes,
  'projectId': task.projectId,
  'section': task.section,
  'due': task.due?.toIso8601String(),
  'hasTime': task.hasTime,
  'priority': task.priority.name,
  'estimate': task.estimate,
  'labelIds': task.labelIds,
  'recurrence': switch (task.recurrence) {
    null => null,
    final rule => {
      'unit': rule.unit.name,
      'every': rule.every,
      'anchorDay': rule.anchorDay,
    },
  },
  'subtasks': [
    for (final s in task.subtasks) {'title': s.title, 'done': s.done},
  ],
  'comments': [
    for (final c in task.comments)
      {'author': c.author, 'body': c.body, 'at': c.at.toIso8601String()},
  ],
  'completedAt': task.completedAt?.toIso8601String(),
};

TaskFilter filterFromJson(Json json) => TaskFilter(
  id: json['id'] as String,
  name: json['name'] as String,
  query: json['query'] as String? ?? '',
  window: DueWindow.values.byName(json['window'] as String),
  priorities: {
    for (final p in _strings(json['priorities'])) TaskPriority.values.byName(p),
  },
  labelIds: _strings(json['labelIds']).toSet(),
  projectId: json['projectId'] as String?,
  includeDone: json['includeDone'] as bool? ?? false,
  sort: TaskSort.values.byName(json['sort'] as String),
);

Json filterToJson(TaskFilter filter) => {
  'id': filter.id,
  'name': filter.name,
  'query': filter.query,
  'window': filter.window.name,
  'priorities': [for (final p in filter.priorities) p.name],
  'labelIds': filter.labelIds.toList(),
  'projectId': filter.projectId,
  'includeDone': filter.includeDone,
  'sort': filter.sort.name,
};

ProjectTemplate templateFromJson(Json json) => ProjectTemplate(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String? ?? '',
  color: (json['color'] as num).toInt(),
  items: [
    for (final item in _list(json['items']))
      TemplateItem(
        title: item['title'] as String,
        dayOffset: (item['dayOffset'] as num?)?.toInt(),
        section: item['section'] as String?,
        estimate: (item['estimate'] as num? ?? 0).toInt(),
        priority: TaskPriority.values.byName(item['priority'] as String),
      ),
  ],
);

Json templateToJson(ProjectTemplate template) => {
  'id': template.id,
  'name': template.name,
  'description': template.description,
  'color': template.color,
  'items': [
    for (final item in template.items)
      {
        'title': item.title,
        'dayOffset': item.dayOffset,
        'section': item.section,
        'estimate': item.estimate,
        'priority': item.priority.name,
      },
  ],
};
